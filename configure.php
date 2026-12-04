<?php
/**
 * Configuração partilhada do Gestor-Ginasio.
 *
 * Este ficheiro VAI para o repositório e não deve conter credenciais reais.
 * Para usar valores diferentes na tua máquina, copia configure.local.example.php
 * para configure.local.php (ignorado pelo Git) e altera lá só o que precisares.
 */

$config = [
    'db_host'    => 'localhost',
    'db_port'    => 3306,
    'db_name'    => 'gestor_ginasio',
    'db_user'    => 'root',
    'db_pass'    => '',
    'db_charset' => 'utf8mb4',
    'base_url'   => '/Gestor-Ginasio',
    'debug'      => true,
];

// Sobreposições locais de cada membro do grupo (não versionadas).
$localConfig = __DIR__ . '/configure.local.php';
if (is_file($localConfig)) {
    $config = array_merge($config, require $localConfig);
}

define('DB_HOST', $config['db_host']);
define('DB_PORT', (int) $config['db_port']);
define('DB_NAME', $config['db_name']);
define('DB_USER', $config['db_user']);
define('DB_PASS', $config['db_pass']);
define('DB_CHARSET', $config['db_charset']);
define('BASE_URL', rtrim($config['base_url'], '/'));
define('APP_DEBUG', (bool) $config['debug']);

ini_set('display_errors', APP_DEBUG ? '1' : '0');
error_reporting(APP_DEBUG ? E_ALL : 0);
date_default_timezone_set('Europe/Lisbon');

/**
 * Devolve a ligação PDO à base de dados (criada uma única vez).
 */
function db(): PDO
{
    static $pdo = null;

    if ($pdo === null) {
        $dsn = sprintf(
            'mysql:host=%s;port=%d;dbname=%s;charset=%s',
            DB_HOST,
            DB_PORT,
            DB_NAME,
            DB_CHARSET
        );

        try {
            $pdo = new PDO($dsn, DB_USER, DB_PASS, [
                PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES   => false,
            ]);
        } catch (PDOException $e) {
            http_response_code(500);
            exit(APP_DEBUG ? 'Erro na ligação à base de dados: ' . $e->getMessage()
                           : 'Erro na ligação à base de dados.');
        }
    }

    return $pdo;
}
