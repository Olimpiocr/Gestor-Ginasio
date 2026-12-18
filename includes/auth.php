<?php
/**
 * Autenticação do Gestor-Ginasio.
 *
 * Usa apenas a tabela `utilizadores` (email, password_hash, perfil, ativo).
 * - "Lembrar-me": o cookie da sessão passa a durar LEMBRAR_DIAS dias.
 * - Bloqueio: MAX_TENTATIVAS falhas seguidas bloqueiam o formulário
 *   durante BLOQUEIO_MINUTOS (guardado na sessão).
 */

require_once __DIR__ . '/../configure.php';

const LEMBRAR_DIAS     = 30;
const MAX_TENTATIVAS   = 5;
const BLOQUEIO_MINUTOS = 15;

// As sessões "lembradas" não podem ser apagadas pelo PHP antes do prazo.
ini_set('session.gc_maxlifetime', (string) (LEMBRAR_DIAS * 86400));
ini_set('session.use_strict_mode', '1');

if (session_status() !== PHP_SESSION_ACTIVE) {
    session_set_cookie_params([
        'lifetime' => 0,
        'path'     => '/',
        'secure'   => !empty($_SERVER['HTTPS']),
        'httponly' => true,
        'samesite' => 'Lax',
    ]);
    session_start();
}

/** Escapa texto para HTML. */
function e(?string $texto): string
{
    return htmlspecialchars((string) $texto, ENT_QUOTES, 'UTF-8');
}

/** Token CSRF da sessão (criado na primeira chamada). */
function csrf_token(): string
{
    if (empty($_SESSION['csrf'])) {
        $_SESSION['csrf'] = bin2hex(random_bytes(32));
    }
    return $_SESSION['csrf'];
}

function csrf_valido(?string $token): bool
{
    return is_string($token) && hash_equals(csrf_token(), $token);
}

/** Utilizador com sessão iniciada, ou null. */
function utilizador_atual(): ?array
{
    return $_SESSION['utilizador'] ?? null;
}

/** Redireciona para o login se não houver sessão (usar no topo das páginas privadas). */
function exigir_login(array $perfis = []): array
{
    $u = utilizador_atual();
    if ($u === null) {
        header('Location: login.php');
        exit;
    }
    if ($perfis && !in_array($u['perfil'], $perfis, true)) {
        http_response_code(403);
        exit('Não tens permissão para aceder a esta página.');
    }
    return $u;
}

/** Segundos que faltam para acabar o bloqueio (0 = não bloqueado). */
function segundos_bloqueado(): int
{
    $fim = $_SESSION['login_bloqueado_ate'] ?? 0;
    return max(0, $fim - time());
}

function registar_falha(): void
{
    $_SESSION['login_falhas'] = ($_SESSION['login_falhas'] ?? 0) + 1;
    if ($_SESSION['login_falhas'] >= MAX_TENTATIVAS) {
        $_SESSION['login_bloqueado_ate'] = time() + BLOQUEIO_MINUTOS * 60;
        $_SESSION['login_falhas'] = 0;
    }
}

/**
 * Tenta iniciar sessão. Devolve null em caso de sucesso ou a mensagem de erro.
 */
function iniciar_sessao(string $email, string $password, bool $lembrar): ?string
{
    if (segundos_bloqueado() > 0) {
        return 'Demasiadas tentativas falhadas. Tenta novamente daqui a '
            . ceil(segundos_bloqueado() / 60) . ' min.';
    }

    $stmt = db()->prepare(
        'SELECT id, nome, email, password_hash, perfil, tipo_treinador, ativo
           FROM utilizadores WHERE email = ? LIMIT 1'
    );
    $stmt->execute([$email]);
    $u = $stmt->fetch();

    // Mesma mensagem para email inexistente e password errada.
    if (!$u || !password_verify($password, $u['password_hash'])) {
        registar_falha();
        return 'Email ou palavra-passe incorretos.';
    }
    if (!(int) $u['ativo']) {
        return 'Esta conta está desativada. Contacta a receção.';
    }

    // Atualiza o hash se o PHP passar a usar um algoritmo/custo mais forte.
    if (password_needs_rehash($u['password_hash'], PASSWORD_DEFAULT)) {
        db()->prepare('UPDATE utilizadores SET password_hash = ? WHERE id = ?')
            ->execute([password_hash($password, PASSWORD_DEFAULT), $u['id']]);
    }

    session_regenerate_id(true);
    unset($_SESSION['login_falhas'], $_SESSION['login_bloqueado_ate']);
    $_SESSION['utilizador'] = [
        'id'             => (int) $u['id'],
        'nome'           => $u['nome'],
        'email'          => $u['email'],
        'perfil'         => $u['perfil'],
        'tipo_treinador' => $u['tipo_treinador'],
    ];

    if ($lembrar) {
        setcookie(session_name(), session_id(), [
            'expires'  => time() + LEMBRAR_DIAS * 86400,
            'path'     => '/',
            'secure'   => !empty($_SERVER['HTTPS']),
            'httponly' => true,
            'samesite' => 'Lax',
        ]);
    }

    return null;
}

function terminar_sessao(): void
{
    $_SESSION = [];
    setcookie(session_name(), '', [
        'expires'  => time() - 3600,
        'path'     => '/',
        'secure'   => !empty($_SERVER['HTTPS']),
        'httponly' => true,
        'samesite' => 'Lax',
    ]);
    session_destroy();
}
