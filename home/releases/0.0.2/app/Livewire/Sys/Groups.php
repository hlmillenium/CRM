<?php

namespace App\Livewire\Sys;

use App\Services\GroupService;
use Illuminate\Validation\ValidationException;
use Livewire\Component;
use Throwable;

final class Groups extends Component
{
    public string $groupCode = '';
    public string $groupName = '';
    public string $groupDescription = '';
    public ?int $editingId = null;
    public bool $includeDisabled = true;
    public ?int $permissionGroupId = null;
    public string $permissionResource = '';
    public string $permissionAction = 'READ';
    public string $permissionEffect = 'ALLOW';
    public string $permissionScope = 'GLOBAL';
    public string $permissionBranchId = '';

    public function save(GroupService $groups): void
    {
        try {
            $payload = [
                'GROUP_CODE' => $this->groupCode,
                'GROUP_NAME' => $this->groupName,
                'GROUP_DESCRIPTION' => $this->groupDescription,
            ];

            if ($this->editingId === null) {
                $groups->create($payload);
                session()->flash('groupStatus', 'Grupo creado correctamente.');
            } else {
                $groups->update($this->editingId, $payload);
                session()->flash('groupStatus', 'Grupo actualizado correctamente.');
            }
            $this->resetForm();
        } catch (ValidationException $exception) {
            $this->setErrorBag($exception->validator->errors());
        } catch (Throwable) {
            $this->addError('form', 'No fue posible guardar el grupo. Código: GROUP-SAVE-001.');
        }
    }

    public function edit(int $groupId, GroupService $groups): void
    {
        $group = collect($groups->list(true))->firstWhere('GROUP_ID', $groupId);
        if ($group === null || (string) $group->GROUP_DISABLED === '1') {
            $this->addError('form', 'El grupo no está disponible para edición.');
            return;
        }

        $this->editingId = (int) $group->GROUP_ID;
        $this->groupCode = (string) $group->GROUP_CODE;
        $this->groupName = (string) $group->GROUP_NAME;
        $this->groupDescription = (string) ($group->GROUP_DESCRIPTION ?? '');
        $this->resetValidation();
    }

    public function disable(int $groupId, GroupService $groups): void
    {
        try {
            $groups->disable($groupId);
            session()->flash('groupStatus', 'Grupo deshabilitado correctamente.');
        } catch (Throwable) {
            $this->addError('form', 'No fue posible deshabilitar el grupo. Código: GROUP-DISABLE-001.');
        }
    }

    public function enable(int $groupId, GroupService $groups): void
    {
        try {
            $groups->enable($groupId);
            session()->flash('groupStatus', 'Grupo rehabilitado correctamente.');
        } catch (ValidationException $exception) {
            $this->setErrorBag($exception->validator->errors());
        } catch (Throwable) {
            $this->addError('form', 'No fue posible rehabilitar el grupo. Código: GROUP-ENABLE-001.');
        }
    }

    public function cancelEdit(): void
    {
        $this->resetForm();
    }

    public function savePermission(GroupService $groups): void
    {
        try {
            if ($this->permissionGroupId === null) throw ValidationException::withMessages(['permission' => 'Seleccione un grupo.']);
            $groups->savePermission($this->permissionGroupId, ['RESOURCE' => $this->permissionResource, 'ACTION' => $this->permissionAction, 'EFFECT' => $this->permissionEffect, 'SCOPE' => $this->permissionScope, 'BRANCH_ID' => $this->permissionBranchId]);
            session()->flash('groupStatus', 'Permiso guardado correctamente.');
            $this->reset(['permissionResource', 'permissionBranchId']);
        } catch (ValidationException $exception) { $this->setErrorBag($exception->validator->errors()); }
        catch (Throwable) { $this->addError('permission', 'No fue posible guardar el permiso. Código: GROUP-PERMISSION-001.'); }
    }

    public function render(GroupService $groups)
    {
        return view('livewire.sys.groups', [
            'groups' => $groups->list($this->includeDisabled),
            'permissions' => $this->permissionGroupId === null ? [] : $groups->permissions($this->permissionGroupId),
        ])->layout('layouts.crm');
    }

    private function resetForm(): void
    {
        $this->reset(['groupCode', 'groupName', 'groupDescription', 'editingId']);
        $this->resetValidation();
    }
}
