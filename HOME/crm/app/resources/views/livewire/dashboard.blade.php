<main>
    <header>
        <div>
            <strong>CRM SERVICIOS</strong>
            <p>{{ $branchName }}</p>
        </div>
        <div>
            <span>{{ $userName }}</span>
            <button type="button" wire:click="logout">Cerrar sesión</button>
        </div>
    </header>

    <nav aria-label="Menú principal">
        <a href="#ordenes">Órdenes</a>
        <a href="#clientes">Clientes</a>
        <a href="#stock">Stock</a>
        <a href="#auxiliares">Auxiliares</a>
        <a href="#configuracion">Configuración</a>
        @if (in_array('SYS_USERS', array_keys(session('crm.privileges.TABLES', [])), true))
            <a href="{{ route('crm.sys.users') }}">Usuarios</a>
        @endif
        @if (in_array('SYS_GROUPS', array_keys(session('crm.privileges.TABLES', [])), true))
            <a href="{{ route('crm.sys.groups') }}">Grupos y permisos</a>
        @endif
    </nav>

    <section aria-label="Área de contenido">
        <h1>Bienvenido</h1>
        <p>El contexto de sesión fue establecido correctamente.</p>
    </section>
</main>
