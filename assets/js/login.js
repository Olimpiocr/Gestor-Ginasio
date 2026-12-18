// Mostrar / esconder a palavra-passe
document.querySelectorAll('.ver-password').forEach(function (botao) {
    var campo = botao.parentElement.querySelector('input');
    botao.addEventListener('click', function () {
        var mostrar = campo.type === 'password';
        campo.type = mostrar ? 'text' : 'password';
        botao.setAttribute('aria-pressed', String(mostrar));
        botao.setAttribute('aria-label', mostrar ? 'Esconder palavra-passe' : 'Mostrar palavra-passe');
        campo.focus();
    });
});
