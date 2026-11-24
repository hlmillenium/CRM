<main aria-labelledby="groups-title">
    <header>
        <div>
            <strong>CRM SERVICIOS</strong>
            <p>{{ session('crm.branch_name', 'Contexto global') }}</p>
        </div>
        <div>
            <span>{{ auth()->user()?->getAttribute('NAME') ?? auth()->user()?->getAttribute('LOGIN_ID') }}</span>
            <form method="post" action="{{ route('logout') }}">
                @csrf
                <button type="submit">Cerrar sesión</button>
            </form>
        </div>
    </header>

    <h1 id="groups-title">Grupos de autorización</h1>
    <p>Administración exclusiva para administradores globales. Los permisos del grupo se gestionarán en una pantalla posterior.</p>

    @if (session('groupStatus'))
        <p role="status">{{ session('groupStatus') }}</p>
    @endif
    @error('form') <p role="alert">{{ $message }}</p> @enderror

    <form wire:submit="save" aria-label="Formulario de grupo">
        <label for="group-code">Código</label>
        <input id="group-code" type="text" wire:model="groupCode" maxlength="60" autocomplete="off">
        @error('groupCode') <p role="alert">{{ $message }}</p> @enderror

        <label for="group-name">Nombre</label>
        <input id="group-name" type="text" wire:model="groupName" maxlength="60">
        @error('groupName') <p role="alert">{{ $message }}</p> @enderror

        <label for="group-description">Descripción</label>
        <textarea id="group-description" wire:model="groupDescription" maxlength="255"></textarea>

        <button type="submit">{{ $editingId === null ? 'Crear grupo' : 'Guardar cambios' }}</button>
        @if ($editingId !== null)
            <button type="button" wire:click="cancelEdit">Cancelar</button>
        @endif
    </form>

    <label>
        <input type="checkbox" wire:model.live="includeDisabled">
        Mostrar grupos deshabilitados
    </label>

    <table>
        <caption>Grupos registrados</caption>
        <thead><tr><th>Código</th><th>Nombre</th><th>Estado</th><th>Acciones</th></tr></thead>
        <tbody>
        @forelse ($groups as $group)
            <tr>
                <td>{{ $group->GROUP_CODE }}</td>
                <td>{{ $group->GROUP_NAME }}</td>
                <td>{{ $group->GROUP_DISABLED === '1' ? 'Deshabilitado' : 'Habilitado' }}</td>
                <td>
                    @if ($group->GROUP_DISABLED === '1')
                        <button type="button" wire:click="enable({{ $group->GROUP_ID }})">Rehabilitar</button>
                    @else
                        <button type="button" wire:click="edit({{ $group->GROUP_ID }})">Editar</button>
                        <button type="button" wire:click="disable({{ $group->GROUP_ID }})" wire:confirm="¿Deshabilitar este grupo?">Deshabilitar</button>
                    @endif
                </td>
            </tr>
        @empty
            <tr><td colspan="4">No hay grupos para mostrar.</td></tr>
        @endforelse
        </tbody>
    </table>

    <h2>Permisos del grupo</h2>
    <label for="permission-group">Grupo</label>
    <select id="permission-group" wire:model.live="permissionGroupId"><option value="">Seleccionar</option>@foreach($groups as $group)<option value="{{ $group->GROUP_ID }}">{{ $group->GROUP_CODE }}</option>@endforeach</select>
    @error('permission') <p role="alert">{{ $message }}</p> @enderror
    <form wire:submit="savePermission">
        <label for="permission-resource">Recurso</label><input id="permission-resource" type="text" wire:model="permissionResource" maxlength="128" placeholder="SYS_USERS">
        <label for="permission-action">Acción</label><select id="permission-action" wire:model="permissionAction"><option>CREATE</option><option>READ</option><option>UPDATE</option><option>DELETE</option><option>LIST</option><option>DISABLE</option><option>*</option></select>
        <label for="permission-effect">Efecto</label><select id="permission-effect" wire:model="permissionEffect"><option>ALLOW</option><option>DENY</option></select>
        <label for="permission-scope">Alcance</label><select id="permission-scope" wire:model="permissionScope"><option>GLOBAL</option><option>BRANCH</option></select>
        <label for="permission-branch">BRANCH_ID si corresponde</label><input id="permission-branch" type="number" min="1" wire:model="permissionBranchId">
        <button type="submit">Guardar permiso</button>
    </form>
    <table><caption>Permisos declarados</caption><thead><tr><th>Recurso</th><th>Acción</th><th>Efecto</th><th>Alcance</th><th>Sucursal</th></tr></thead><tbody>@forelse($permissions as $permission)<tr><td>{{ $permission->RESOURCE }}</td><td>{{ $permission->ACTION }}</td><td>{{ $permission->EFFECT }}</td><td>{{ $permission->SCOPE }}</td><td>{{ $permission->BRANCH_ID ?? 'Global' }}</td></tr>@empty<tr><td colspan="5">Seleccione un grupo para consultar sus permisos.</td></tr>@endforelse</tbody></table>
</main>
