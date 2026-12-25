<?php

namespace App\Livewire\Auth;

use App\Services\PrivilegeService;
use Illuminate\Support\Facades\Auth;
use Livewire\Component;
use App\Services\AuditService;

final class BranchSelection extends Component
{
    public ?int $selectedBranchId = null;

    /** @var list<array{BRANCH_ID:int,BCH_NAME:string,DIVISION_ID:int,BCH_TIMEZONE:string}> */
    public array $branches = [];

    public function mount(PrivilegeService $privilegeService): void
    {
        $user = Auth::user();
        if (!$user) {
            $this->redirectRoute('login', navigate: true);
            return;
        }

        if (session('crm.requires_password_change', false)) {
            $this->redirectRoute('crm.password.change', navigate: true);
            return;
        }

        $privileges = session('crm.privileges');
        if (!is_array($privileges)) {
            Auth::logout();
            $this->redirectRoute('login', navigate: true);
            return;
        }

        $this->branches = $privilegeService->activeBranchesFor($user, $privileges);
        $isGlobal = ($privileges['SCOPE'] ?? null) === 'GLOBAL';
        if ($isGlobal && $this->branches !== []) {
            array_unshift($this->branches, [
                'BRANCH_ID' => 0,
                'BCH_NAME' => 'Información Consolidada de CRM Servicio',
                'DIVISION_ID' => 2,
                'BCH_TIMEZONE' => 'America/Argentina/Buenos_Aires',
            ]);
        }

        if ($this->branches === [] || ($this->branches === [] && ($privileges['ROLE'] ?? null) !== 'GLOBAL_ADMIN')) {
            $this->addError('selectedBranchId', 'No existe una sucursal activa autorizada.');
            return;
        }

        if (($privileges['ROLE'] ?? null) === 'BACKUP_OPERATOR') {
            $this->selectedBranchId = 0;
            $this->confirm($privilegeService);
            return;
        }

        if (count($this->branches) === 1) {
            $this->selectedBranchId = (int) $this->branches[0]['BRANCH_ID'];
        }
    }

    public function confirm(PrivilegeService $privilegeService, AuditService $audit): void
    {
        $this->validate([
            'selectedBranchId' => ['required', 'integer', 'min:0'],
        ]);

        $user = Auth::user();
        $privileges = session('crm.privileges');
        if (!$user || !is_array($privileges)) {
            Auth::logout();
            $this->redirectRoute('login', navigate: true);
            return;
        }
        $currentBranches = $privilegeService->activeBranchesFor($user, $privileges);
        if (($privileges['SCOPE'] ?? null) === 'GLOBAL' && $currentBranches !== []) {
            array_unshift($currentBranches, ['BRANCH_ID' => 0, 'BCH_NAME' => 'Información Consolidada de CRM Servicio', 'DIVISION_ID' => 2, 'BCH_TIMEZONE' => 'America/Argentina/Buenos_Aires']);
        }
        $branchIds = array_map(
            static fn (array $branch): int => (int) $branch['BRANCH_ID'],
            $currentBranches
        );
        if (!in_array((int) $this->selectedBranchId, $branchIds, true)) {
            $this->addError('selectedBranchId', 'La sucursal seleccionada no está autorizada.');
            return;
        }

        $branchId = (int) $this->selectedBranchId;
        $selectedBranch = collect($this->branches)->firstWhere('BRANCH_ID', $branchId);
        $auditBranchId = $branchId > 0 ? $branchId : null;
        session([
            'crm.branch_id' => $branchId,
            'crm.branch_name' => is_array($selectedBranch) ? (string) $selectedBranch['BCH_NAME'] : null,
            'crm.bch_crm' => 2,
            'crm.audit_branch_id' => $auditBranchId,
            'crm.login_pending' => false,
            'crm.last_activity_at' => now()->timestamp,
        ]);
        $audit->record('BRANCH_SELECTED', 'SECURITY', 'GLO_BRANCHES', 'SUCCESS', ['branch_id' => $branchId], $auditBranchId);

        $this->redirectRoute('crm.dashboard', navigate: true);
    }

    public function render()
    {
        return view('livewire.auth.branch-selection')->layout('layouts.auth');
    }
}
