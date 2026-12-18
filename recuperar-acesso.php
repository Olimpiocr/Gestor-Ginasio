<?php require_once __DIR__ . '/includes/auth.php'; ?>
<!DOCTYPE html>
<html lang="pt-PT">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Recuperar acesso · Aurum Athletic Club</title>
    <link rel="icon" href="assets/img/aurum-logo-claro.svg">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Antonio:wght@400;600;700&family=Marcellus&display=swap">
    <link rel="stylesheet" href="assets/css/login.css">
</head>
<body class="pagina-login">
    <header class="topo">
        <img src="assets/img/aurum-logo-claro.svg" alt="Aurum Athletic Club" class="logo">
    </header>

    <main class="cartao" aria-labelledby="titulo">
        <p class="eyebrow">Recuperar acesso</p>
        <h1 id="titulo">Precisas de ajuda?</h1>
        <p class="texto">
            Por segurança, a palavra-passe só pode ser reposta pela <strong>receção do Aurum</strong>.
            Dirige-te ao balcão ou fala com a equipa, que confirma a tua identidade e define uma nova palavra-passe.
        </p>
        <a class="botao" href="login.php">Voltar ao login</a>
    </main>

    <footer class="rodape">
        <p class="lema">A excelência é um hábito.</p>
        <p class="copyright">© <?= date('Y') ?> Aurum Athletic Club</p>
    </footer>
</body>
</html>
