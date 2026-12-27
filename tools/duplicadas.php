<?php
// Detecta funciones PHP con el mismo cuerpo y distinto nombre.
// Uso:  php tools/duplicadas.php          (pre-commit: solo frena duplicados NUEVOS)
//       php tools/duplicadas.php --todas  (lista todos los que ya existen)

function git(string $args): string
{
    exec("git $args", $salida, $codigo);
    if ($codigo !== 0) {
        fwrite(STDERR, "Falló: git $args\n");
        exit(2);
    }
    return implode("\n", $salida);
}

/** Devuelve [ [huella, nombre, línea], ... ] */
function extraerFunciones(string $codigo): array
{
    $t = array_values(array_filter(
        PhpToken::tokenize($codigo),
        fn($x) => !$x->is([T_WHITESPACE, T_COMMENT, T_DOC_COMMENT])
    ));
    $fijas = ['$this', '$_GET', '$_POST', '$_SERVER', '$_SESSION', '$_COOKIE',
              '$_FILES', '$_ENV', '$_REQUEST', '$GLOBALS'];
    $res = [];
    $n = count($t);
    for ($i = 0; $i < $n; $i++) {
        if (!$t[$i]->is(T_FUNCTION)) continue;
        $j = $i + 1;
        if (($t[$j]->text ?? '') === '&') $j++;
        // Sin nombre (closure) o "use function x;": se ignora
        if (($t[$j]->text ?? '') === '(' || ($t[$j + 1]->text ?? '') !== '(') continue;

        $vars = [];
        $firma = [];
        $nivel = 0;
        $conCuerpo = false;
        $largoCuerpo = 0;
        for ($k = $j + 1; $k < $n; $k++) {
            $x = $t[$k];
            if ($nivel === 0 && $x->text === ';') break; // abstracta o interfaz
            if ($x->text === '{' || $x->is([T_CURLY_OPEN, T_DOLLAR_OPEN_CURLY_BRACES])) {
                $nivel++;
                $conCuerpo = true;
            }
            // $a,$b y $x,$y cuentan como iguales
            $firma[] = ($x->is(T_VARIABLE) && !in_array($x->text, $fijas, true))
                ? ($vars[$x->text] ??= '$v' . count($vars))
                : $x->text;
            if ($conCuerpo) $largoCuerpo++;
            if ($x->text === '}' && --$nivel === 0) break;
        }
        if ($conCuerpo && $largoCuerpo > 2) { // ignora cuerpos vacíos
            $res[] = [sha1(implode(' ', $firma)), $t[$j]->text, $t[$i]->line];
        }
    }
    return $res;
}

/** $origen: 'index' (lo que se va a commitear) o 'HEAD' */
function agrupar(string $origen): array
{
    if ($origen === 'HEAD') {
        exec('git rev-parse --verify -q HEAD', $o, $c);
        if ($c !== 0) return []; // primer commit
        $lista = git('ls-tree -r -z --name-only HEAD');
        $prefijo = 'HEAD:';
    } else {
        $lista = git('ls-files -z');
        $prefijo = ':';
    }
    $grupos = [];
    foreach (explode("\0", $lista) as $ruta) {
        if (!str_ends_with($ruta, '.php') || preg_match('#(^|/)vendor/#', $ruta)) continue;
        $codigo = shell_exec('git show ' . escapeshellarg($prefijo . $ruta));
        foreach (extraerFunciones((string) $codigo) as [$huella, $nombre, $linea]) {
            $grupos[$huella][] = "$nombre()  $ruta:$linea";
        }
    }
    return $grupos;
}

chdir(trim(git('rev-parse --show-toplevel')));
$todas = in_array('--todas', $argv, true);
$antes = $todas ? [] : agrupar('HEAD');
$errores = 0;

foreach (agrupar('index') as $huella => $lugares) {
    $cantidad = count($lugares);
    if ($cantidad < 2 || (!$todas && $cantidad <= count($antes[$huella] ?? []))) continue;
    $errores++;
    echo "Funciones duplicadas:\n  " . implode("\n  ", $lugares) . "\n";
}

if ($errores) {
    echo "\nDejá una sola y llamala desde los demás lugares.\n";
    exit(1);
}
