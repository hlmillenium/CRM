<main aria-labelledby="titulo-acceso">
    <h1 id="titulo-acceso">Iniciar sesión</h1>
    <form wire:submit="authenticate">
        <label for="usuario">Usuario</label>
        <input id="usuario" name="usuario" wire:model="loginId" autocomplete="username"
               autocapitalize="none" spellcheck="false" maxlength="32" required
               @error('loginId') aria-invalid="true" aria-describedby="error-usuario" @enderror>
        @error('loginId') <p id="error-usuario" role="alert">{{ $message }}</p> @enderror

        <label for="contrasena">Contraseña</label>
        <input id="contrasena" name="contrasena" type="password" wire:model="password"
               autocomplete="current-password" required
               @error('password') aria-invalid="true" aria-describedby="error-contrasena" @enderror>
        @error('password') <p id="error-contrasena" role="alert">{{ $message }}</p> @enderror

        <button type="submit">Ingresar</button>
    </form>
</main>
