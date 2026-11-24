<?php

namespace App\Livewire;

use Illuminate\Support\Facades\Auth;
use Livewire\Component;

final class Dashboard extends Component
{
    public function logout(): void
    {
        Auth::logout();
        session()->invalidate();
        session()->regenerateToken();
        $this->redirectRoute('login', navigate: true);
    }

    public function render()
    {
        $branchId = (int) session('crm.branch_id', 0);
        $branchName = $branchId === 0
            ? 'Información Consolidada de CRM Servicio'
            : (string) session('crm.branch_name', 'Sucursal seleccionada');

        return view('livewire.dashboard', [
            'userName' => (string) (Auth::user()?->getAttribute('NAME') ?? ''),
            'branchName' => $branchName,
        ])->layout('layouts.crm');
    }
}
