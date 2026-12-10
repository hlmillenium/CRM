<?php

namespace App\Livewire\Sys;

use App\Services\UserAdminService;
use Illuminate\Validation\ValidationException;
use Livewire\Component;
use Throwable;

final class Users extends Component
{
    public string $loginId = '';
    public string $name = '';
    public string $email = '';
    public string $role = 'BRANCH_USER';
    public string $branchId = '';
    public string $password = '';
    public ?int $editingId = null;
    public bool $includeDisabled = true;
    public array $selectedGroupIds = [];
    public array $selectedBranchIds = [];

    public function save(UserAdminService $users): void
    {
        try {
            $payload = ['LOGIN_ID' => $this->loginId, 'NAME' => $this->name, 'USR_EMAIL' => $this->email, 'ROLE' => $this->role, 'BRANCH_ID' => $this->branchId];
            if ($this->editingId === null) {
                $payload['PASSWORD'] = $this->password;
                $created = $users->create($payload);
                $this->editingId = (int) $created->USERS_ID;
                session()->flash('userStatus', 'Usuario creado correctamente.');
            } else {
                $users->update($this->editingId, $payload);
                session()->flash('userStatus', 'Usuario actualizado correctamente.');
            }
            $users->syncAssignments($this->editingId, $this->selectedGroupIds, $this->selectedBranchIds);
            $this->resetForm();
        } catch (ValidationException $e) { $this->setErrorBag($e->validator->errors()); }
        catch (Throwable) { $this->addError('form', 'No fue posible guardar el usuario. Código: USER-SAVE-001.'); }
    }

    public function edit(int $userId, UserAdminService $users): void
    {
        $user = collect($users->list(true))->firstWhere('USERS_ID', $userId);
        if ($user === null || $user->USER_DISABLED === '1') { $this->addError('form', 'El usuario no está disponible para edición.'); return; }
        $this->editingId = (int) $user->USERS_ID; $this->loginId = (string) $user->LOGIN_ID; $this->name = (string) $user->NAME;
        $this->email = (string) $user->USR_EMAIL; $this->role = (string) $user->ROLE; $this->branchId = (string) $user->BRANCH_ID; $this->password = '';
        $assignments = $users->assignments($userId); $this->selectedGroupIds = $assignments['groups']; $this->selectedBranchIds = $assignments['branches'];
        $this->resetValidation();
    }

    public function disable(int $userId, UserAdminService $users): void
    {
        try { $users->disable($userId); session()->flash('userStatus', 'Usuario deshabilitado correctamente.'); }
        catch (ValidationException $e) { $this->setErrorBag($e->validator->errors()); }
        catch (Throwable) { $this->addError('form', 'No fue posible deshabilitar el usuario. Código: USER-DISABLE-001.'); }
    }

    public function enable(int $userId, UserAdminService $users): void
    {
        try { $users->enable($userId); session()->flash('userStatus', 'Usuario rehabilitado correctamente.'); }
        catch (ValidationException $e) { $this->setErrorBag($e->validator->errors()); }
        catch (Throwable) { $this->addError('form', 'No fue posible rehabilitar el usuario. Código: USER-ENABLE-001.'); }
    }

    public function cancelEdit(): void { $this->resetForm(); }

    public function render(UserAdminService $users)
    {
        return view('livewire.sys.users', ['users' => $users->list($this->includeDisabled), 'branches' => $users->branches(), 'groups' => $users->groups()])->layout('layouts.crm');
    }

    private function resetForm(): void { $this->reset(['loginId', 'name', 'email', 'role', 'branchId', 'password', 'editingId', 'selectedGroupIds', 'selectedBranchIds']); $this->role = 'BRANCH_USER'; $this->resetValidation(); }
}
