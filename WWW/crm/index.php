<?php
declare(strict_types=1);
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#101827">
    <title>CRM | Acceso</title>

    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 24px;
            font-family: system-ui, -apple-system, "Segoe UI", sans-serif;
            color: #f8fafc;
            background:
                radial-gradient(circle at 15% 20%, #1e3a5f 0, transparent 38%),
                radial-gradient(circle at 85% 80%, #312e81 0, transparent 38%),
                #101827;
        }

        .container {
            width: 100%;
            max-width: 760px;
            text-align: center;
        }

        .logo {
            width: 68px;
            height: 68px;
            display: grid;
            place-items: center;
            margin: 0 auto 24px;
            border: 1px solid #475569;
            border-radius: 20px;
            background: #1e293b;
            font-size: 30px;
            font-weight: 800;
            color: #60a5fa;
        }

        h1 {
            font-size: clamp(30px, 5vw, 42px);
            letter-spacing: -1.5px;
            margin-bottom: 10px;
        }

        .subtitle {
            color: #94a3b8;
            font-size: 16px;
            margin-bottom: 42px;
        }

        .links {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
        }

        .card {
            display: block;
            padding: 30px 22px;
            text-align: left;
            text-decoration: none;
            color: #f8fafc;
            background: rgba(30, 41, 59, 0.85);
            border: 1px solid #334155;
            border-radius: 18px;
            transition: transform .2s, border-color .2s,
                        background .2s;
        }

        .card:hover {
            transform: translateY(-5px);
            border-color: #60a5fa;
            background: #25354b;
        }

        .icon {
            font-size: 30px;
            margin-bottom: 20px;
        }

        .card h2 {
            font-size: 19px;
            margin-bottom: 9px;
        }

        .card p {
            color: #94a3b8;
            font-size: 14px;
            line-height: 1.5;
        }

        .arrow {
            display: block;
            margin-top: 24px;
            color: #60a5fa;
            font-size: 14px;
            font-weight: 600;
        }

        footer {
            margin-top: 48px;
            color: #64748b;
            font-size: 12px;
        }

        @media (max-width: 560px) {
            .links {
                grid-template-columns: 1fr;
            }

            .card {
                padding: 24px;
            }
        }
    </style>
</head>

<body>
    <main class="container">
        <div class="logo">C</div>

        <h1>CRM</h1>
        <p class="subtitle">Sistema de gestión</p>

        <div class="links">
            <a class="card" href="/crm/app/index.php">
                <div class="icon">▣</div>
                <h2>Ingresar al CRM</h2>
                <p>Acceder al sistema de gestión.</p>
                <span class="arrow">Ingresar →</span>
            </a>

            <a class="card" href="../instalador1/instalador.php">
                <div class="icon">⚙</div>
                <h2>Instalación</h2>
                <p>Acceder al instalador y configuración inicial.</p>
                <span class="arrow">Abrir instalador →</span>
            </a>
        </div>

        <footer>CRM · Sistema de gestión</footer>
    </main>
</body>
</html>
