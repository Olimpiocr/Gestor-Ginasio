<?php
require_once __DIR__ . '/includes/auth.php';

if (utilizador_atual()) {
    header('Location: index.php');
    exit;
}

$erro  = null;
$email = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $email    = trim($_POST['email'] ?? '');
    $password = $_POST['password'] ?? '';
    $lembrar  = !empty($_POST['lembrar']);

    if (!csrf_valido($_POST['csrf'] ?? null)) {
        $erro = 'A sessão expirou. Volta a tentar.';
    } elseif (!filter_var($email, FILTER_VALIDATE_EMAIL) || $password === '') {
        $erro = 'Indica um email válido e a palavra-passe.';
    } else {
        $erro = iniciar_sessao($email, $password, $lembrar);
        if ($erro === null) {
            header('Location: index.php');
            exit;
        }
    }
}

$bloqueado = segundos_bloqueado() > 0;
?>
<!DOCTYPE html>
<html lang="pt-PT">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Iniciar sessão · Aurum Athletic Club</title>
    <link rel="icon" href="assets/img/aurum-logo-claro.svg">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Antonio:wght@400;600;700&family=Marcellus&display=swap">
    <link rel="stylesheet" href="assets/css/login.css">
</head>
<body class="pagina-login">
    <header class="topo">
        <img src="assets/img/aurum-logo-claro.svg" alt="Aurum Athletic Club" class="logo">
    </header>

    <main class="cartao" aria-labelledby="titulo-login">
        <p class="eyebrow">Área de gestão</p>
        <h1 id="titulo-login">Bem-vindo de volta</h1>
        <p class="subtitulo">Inicia sessão para aceder ao painel do Aurum.</p>

        <?php if ($erro): ?>
            <div class="alerta" role="alert"><?= e($erro) ?></div>
        <?php endif; ?>

        <form method="post" action="login.php" novalidate>
            <input type="hidden" name="csrf" value="<?= e(csrf_token()) ?>">

            <label class="etiqueta" for="email">Email</label>
            <div class="campo">
                <svg class="icone" viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="5" width="18" height="14" rx="2"/><path d="m3 7 9 6 9-6"/></svg>
                <input type="email" id="email" name="email" value="<?= e($email) ?>"
                       placeholder="nome@aurumclub.pt" autocomplete="username" required
                       <?= $email === '' ? 'autofocus' : '' ?>>
            </div>

            <label class="etiqueta" for="password">Palavra-passe</label>
            <div class="campo">
                <svg class="icone" viewBox="0 0 24 24" aria-hidden="true"><rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/></svg>
                <input type="password" id="password" name="password" placeholder="••••••••••"
                       autocomplete="current-password" required
                       <?= $email !== '' ? 'autofocus' : '' ?>>
                <button type="button" class="ver-password" aria-label="Mostrar palavra-passe" aria-pressed="false">
                    <svg class="olho-aberto" viewBox="0 0 24 24" aria-hidden="true"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/></svg>
                    <svg class="olho-fechado" viewBox="0 0 24 24" aria-hidden="true"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/><path d="M4 4l16 16"/></svg>
                </button>
            </div>

            <div class="linha-opcoes">
                <label class="lembrar">
                    <input type="checkbox" name="lembrar" value="1" checked>
                    <span class="caixa" aria-hidden="true"><svg viewBox="0 0 24 24"><path d="m5 12 5 5 9-10"/></svg></span>
                    Lembrar-me
                </label>
                <a href="recuperar-acesso.php" class="link-dourado">Esqueci-me da palavra-passe</a>
            </div>

            <button type="submit" class="botao" <?= $bloqueado ? 'disabled' : '' ?>>
                Entrar
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
            </button>
        </form>

        <p class="ajuda">Problemas no acesso? <a href="recuperar-acesso.php">Contacta a receção</a></p>
    </main>

    <footer class="rodape">
        <p class="lema">A excelência é um hábito.</p>
        <p class="copyright">© <?= date('Y') ?> Aurum Athletic Club</p>
    </footer>

    <script src="assets/js/login.js"></script>
</body>
</html>
