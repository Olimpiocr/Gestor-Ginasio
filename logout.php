<?php
require_once __DIR__ . '/includes/auth.php';

// Só termina a sessão por POST com token válido (evita logouts por links externos).
if ($_SERVER['REQUEST_METHOD'] === 'POST' && csrf_valido($_POST['csrf'] ?? null)) {
    terminar_sessao();
}

header('Location: login.php');
exit;
