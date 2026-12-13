> **Validação 0.5.0** — Use o projeto Godot desta branch para testar a nova versão. O instalador e a distribuição abaixo continuam na versão estável 0.4.2 até aprovação. [Plano de teste](docs/VALIDACAO-0.5.0.md)

# Sol de Âmbar

RPG de ação em mundo aberto com Godot 4.5.1. **Versão estável 0.4.2** com minimapa e mapa completo aprovados em 13/12/2026.

## Jogar no Windows 64 bits

1. [Baixe a main completa](https://github.com/marmitero/sol-de-ambar/archive/refs/heads/main.zip) e extraia o ZIP.
2. Abra **Instalar.bat** na pasta extraída. O script usa o PowerShell do Windows para reunir as 14 partes de dist, conferir o SHA-256 e extrair a distribuição aprovada.
3. Nas próximas sessões, abra Windows/SolDeAmbar/Jogar.bat.

[Controles e guia](docs/LEIA-ME.txt) · [Histórico](CHANGELOG.md) · [Roadmap](docs/Roadmap-Sol-de-Ambar.md)

Escolha Entrar no Vale para jogar offline. A cooperação em rede local é experimental. Use máquinas da mesma rede de confiança e da mesma versão. Não exponha a porta à internet.

![Vista aérea do Vale](game/atlas.jpg)

## Desenvolvimento

O jogo compilado já inclui o personagem. Para editar a partir do código, use uma cópia licenciada do Sidekick Starter Unity 1.0.4, Blender 4.3.2 no PATH, Python 3 com NumPy e Godot 4.5.1. Na raiz do repositório, execute uma vez antes da primeira importação.

```sh
python prepare.py caminho/para/SIDEKICK_Starter_Unity_2021_3_v1_0_4.unitypackage
godot --headless --path game --import
godot --path game
```

O script monta os módulos, adapta as animações e corrige pesos de cabelo, barba e elmo. Não versione os recursos comerciais isolados. Os arquivos de terceiros seguem as licenças de seus autores. Consulte [créditos](docs/LEIA-ME.txt), [Godot](docs/Godot.txt) e [Quaternius](docs/Quaternius.txt).

Para exportar, execute na raiz `godot --headless --path game --export-pack "Windows Desktop" ../Sol.pck` e use o modelo de exportação Windows x86_64 correspondente à versão do Godot.

## Validação e publicação

Use um perfil descartável de teste. Os modos de teste podem alterar o salvamento. Execute `godot --headless --path game -- --test` e repita substituindo a última opção por `--qa`, `--stride` e `--east`. Repita --east para verificar a persistência. Confira também o mapa em Windows, movimentação, saque e carregamento de perfil anterior.

A main contém entregas aprovadas. A próxima etapa planejada é 0.5.0. Desenvolver em branch própria, entregar uma compilação para validação e, após aprovação, integrar à main, registrar no histórico e marcar a versão com tag vX.Y.Z. O roadmap descreve trabalho futuro.
