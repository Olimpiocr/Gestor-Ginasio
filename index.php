<?php
require_once __DIR__ . '/includes/auth.php';

$u = exigir_login();

$primeiroNome = strtok($u['nome'], ' ');
$inicial      = mb_strtoupper(mb_substr($primeiroNome, 0, 1, 'UTF-8'), 'UTF-8');

$perfis = [
    'admin'        => 'Administrador',
    'rececionista' => 'Receção',
    'treinador'    => 'Treinador',
    'socio'        => 'Sócio',
];

// Páginas ainda por fazer: trocar os "#" pelos ficheiros quando existirem.
$menu = [
    'Membros'     => '#',
    'Aulas'       => '#',
    'Planos'      => '#',
    'Pagamentos'  => '#',
    'Treinadores' => '#',
];
?>
<!DOCTYPE html>
<html lang="pt-PT">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Início · Aurum Athletic Club</title>
    <link rel="icon" href="assets/img/aurum-logo-claro.svg">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Antonio:wght@400;600;700&family=Marcellus&display=swap">
    <link rel="stylesheet" href="assets/css/home.css">
</head>
<body class="pagina-home">
    <header class="barra">
        <a href="index.php" class="marca">
            <img src="assets/img/aurum-logo-claro.svg" alt="Aurum Athletic Club">
        </a>

        <nav class="menu" aria-label="Principal">
            <?php foreach ($menu as $texto => $link): ?>
                <a href="<?= e($link) ?>"><?= e($texto) ?></a>
            <?php endforeach; ?>
        </nav>

        <details class="conta">
            <summary class="avatar" aria-label="Conta de <?= e($u['nome']) ?>"><?= e($inicial) ?></summary>
            <div class="conta-menu">
                <p class="conta-nome"><?= e($u['nome']) ?></p>
                <p class="conta-detalhe"><?= e($perfis[$u['perfil']] ?? $u['perfil']) ?> · <?= e($u['email']) ?></p>
                <form method="post" action="logout.php">
                    <input type="hidden" name="csrf" value="<?= e(csrf_token()) ?>">
                    <button type="submit">Terminar sessão</button>
                </form>
            </div>
        </details>
    </header>

    <main class="hero">
        <p class="eyebrow">Bem-vindo, <?= e($primeiroNome) ?></p>
        <h1>Treina com força.<br>Gere com precisão.</h1>
        <p class="intro">O painel do Aurum Athletic Club reúne membros, aulas e pagamentos num só lugar.</p>
        <div class="acoes">
            <a href="#" class="botao botao-dourado">
                Abrir painel
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
            </a>
            <a href="#" class="botao botao-contorno">Ver aulas de hoje</a>
        </div>
    </main>

    <script>
        // Fecha o menu da conta ao clicar fora dele ou ao carregar em Esc.
        (function () {
            var conta = document.querySelector('.conta');
            document.addEventListener('click', function (ev) {
                if (conta.open && !conta.contains(ev.target)) conta.open = false;
            });
            document.addEventListener('keydown', function (ev) {
                if (ev.key === 'Escape' && conta.open) {
                    conta.open = false;
                    conta.querySelector('summary').focus();
                }
            });
        })();
    </script>
</body>
</html>
