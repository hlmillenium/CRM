<!doctype html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Acceso · CRM SERVICIOS</title>
    @vite('resources/css/app.css')
    <link rel="stylesheet" href="{{ asset('acceso.css') }}?v={{ substr(hash_file('sha256', public_path('acceso.css')), 0, 12) }}">
    @livewireStyles
</head>
<body>
    <div class="acceso">
        <header class="marca">
            <img src="{{ asset('images/service_image_seguro.jpg') }}" alt="" width="112" height="84">
            <span>CRM SERVICIOS</span>
        </header>
        @if (session('authStatus'))
            <p role="status">{{ session('authStatus') }}</p>
        @endif
        {{ $slot }}
    </div>
    @livewireScripts
</body>
</html>
