<main aria-labelledby="password-title">
    <h1 id="password-title">Cambiar contraseña</h1>
    <p>Debe establecer una nueva contraseña antes de continuar.</p>
    <form wire:submit="save">
        <label for="current-password">Contraseña actual</label><input id="current-password" type="password" wire:model="currentPassword" autocomplete="current-password">@error('currentPassword')<p role="alert">{{ $message }}</p>@enderror
        <label for="new-password">Nueva contraseña</label><input id="new-password" type="password" wire:model="newPassword" autocomplete="new-password">@error('newPassword')<p role="alert">{{ $message }}</p>@enderror
        <label for="new-password-confirmation">Confirmar contraseña</label><input id="new-password-confirmation" type="password" wire:model="newPasswordConfirmation" autocomplete="new-password">@error('newPasswordConfirmation')<p role="alert">{{ $message }}</p>@enderror
        <button type="submit">Actualizar contraseña</button>
    </form>
</main>
