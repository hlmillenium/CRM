<main aria-labelledby="users-title">
    <h1 id="users-title">Usuarios</h1>
    @if (session('userStatus')) <p role="status">{{ session('userStatus') }}</p> @endif
    @error('form') <p role="alert">{{ $message }}</p> @enderror
    <form wire:submit="save">
        <label for="login-id">LOGIN_ID</label><input id="login-id" type="text" wire:model="loginId" maxlength="32" @disabled($editingId !== null)>@error('loginId')<p role="alert">{{ $message }}</p>@enderror
        <label for="user-name">Nombre</label><input id="user-name" type="text" wire:model="name" maxlength="50">@error('name')<p role="alert">{{ $message }}</p>@enderror
        <label for="user-email">Email</label><input id="user-email" type="email" wire:model="email" maxlength="150">@error('email')<p role="alert">{{ $message }}</p>@enderror
        <label for="user-role">Rol</label><select id="user-role" wire:model="role" @disabled($editingId !== null)><option>GLOBAL_ADMIN</option><option>BRANCH_ADMIN</option><option>GLOBAL_USER</option><option>BRANCH_USER</option><option>GENERAL_MANAGER</option><option>BRANCH_MANAGER</option><option>BRANCH_SUPERVISOR</option><option>BRANCH_SUPERVISOR_CASH</option><option>BACKUP_OPERATOR</option><option>BRANCH_CASHIER_MANAGER</option><option>BRANCH_CASHIER</option></select>
        <label for="branch-id">Sucursal predeterminada</label><select id="branch-id" wire:model="branchId"><option value="">Seleccionar</option>@foreach($branches as $branch)<option value="{{ $branch->BRANCH_ID }}">{{ $branch->BCH_NAME }}</option>@endforeach</select>@error('branchId')<p role="alert">{{ $message }}</p>@enderror
        <fieldset><legend>Grupos activos</legend>@foreach($groups as $group)<label><input type="checkbox" value="{{ $group->GROUP_ID }}" wire:model="selectedGroupIds">{{ $group->GROUP_CODE }}</label>@endforeach</fieldset>
        <fieldset><legend>Sucursales autorizadas</legend>@foreach($branches as $branch)<label><input type="checkbox" value="{{ $branch->BRANCH_ID }}" wire:model="selectedBranchIds">{{ $branch->BCH_NAME }}</label>@endforeach</fieldset>
        @if ($editingId === null)<label for="user-password">Contraseña inicial</label><input id="user-password" type="password" wire:model="password" autocomplete="new-password">@error('password')<p role="alert">{{ $message }}</p>@enderror @endif
        <button type="submit">{{ $editingId === null ? 'Crear usuario' : 'Guardar cambios' }}</button>@if($editingId !== null)<button type="button" wire:click="cancelEdit">Cancelar</button>@endif
    </form>
    <label><input type="checkbox" wire:model.live="includeDisabled"> Mostrar deshabilitados</label>
    <table><caption>Usuarios registrados</caption><thead><tr><th>LOGIN_ID</th><th>Nombre</th><th>Rol</th><th>Email</th><th>Estado</th><th>Acciones</th></tr></thead><tbody>
    @forelse($users as $user)<tr><td>{{ $user->LOGIN_ID }}</td><td>{{ $user->NAME }}</td><td>{{ $user->ROLE }}</td><td>{{ $user->USR_EMAIL }}</td><td>{{ $user->USER_DISABLED === '1' ? 'Deshabilitado' : 'Habilitado' }}</td><td>@if($user->USER_DISABLED === '1')<button type="button" wire:click="enable({{ $user->USERS_ID }})">Rehabilitar</button>@else<button type="button" wire:click="edit({{ $user->USERS_ID }})">Editar</button><button type="button" wire:click="disable({{ $user->USERS_ID }})" wire:confirm="¿Deshabilitar este usuario?">Deshabilitar</button>@endif</td></tr>@empty<tr><td colspan="6">No hay usuarios para mostrar.</td></tr>@endforelse
    </tbody></table>
</main>
