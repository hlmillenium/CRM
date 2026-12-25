<main aria-labelledby="titulo-acceso">
    <h1 id="titulo-acceso">Iniciar sesión</h1>
    <form wire:submit="authenticate">
        <label for="usuario">Usuario</label>
        <input id="usuario" name="usuario" wire:model="loginId" autocomplete="username"
               autocapitalize="none" spellcheck="false" maxlength="32" required
               @error('loginId') aria-invalid="true" aria-describedby="error-usuario" @enderror>
        @error('loginId') <p id="error-usuario" role="alert">{{ $message }}</p> @enderror

        <label for="contrasena">Contraseña</label>
        <div x-data="{ visible: false }">
            <input id="contrasena" name="contrasena" type="password" x-bind:type="visible ? 'text' : 'password'"
                   wire:model="password" autocomplete="current-password" required
                   @error('password') aria-invalid="true" aria-describedby="error-contrasena" @enderror>
            <button type="button" x-on:click="visible = !visible"
                    x-bind:aria-pressed="visible"
                    x-bind:aria-label="visible ? 'Ocultar contraseña' : 'Mostrar contraseña'"
                    x-text="visible ? 'Ocultar contraseña' : 'Mostrar contraseña'">
                Mostrar contraseña
            </button>
        </div>
        @error('password') <p id="error-contrasena" role="alert">{{ $message }}</p> @enderror

        <button type="submit" wire:loading.attr="disabled" wire:target="authenticate">
            <span wire:loading.remove wire:target="authenticate">Ingresar</span>
            <span wire:loading wire:target="authenticate">Validando…</span>
        </button>
    </form>
</main>
