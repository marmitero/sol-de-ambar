# 0.5.0 • Validação pendente

Esta etapa extrai catálogo, estoque, cálculos e persistência. Não introduz novos equipamentos. A maestria de Ana preserva o grau e os bônus originais. As Botas do Vento reduzem a recarga de cinco para três segundos, sem ocupar espaço.

1. Feche o jogo. Guarde uma cópia de %APPDATA%/Godot/app_userdata/Sol de Âmbar.
2. Abra a compilação de validação. Confira nome, aparência, nível, moedas, materiais, dano, vida, grau e missões.
3. Use Q com e sem a conquista em perfis distintos. Produza uma poção. Feche, reabra e confira que houve um único débito.
4. Verifique se vale1.json permaneceu intacto e se perfil.json contém schema 1. O arquivo mais recente tem prioridade. Não há sincronização reversa com a 0.4.2.
5. Para repetir os testes de migração em Linux, execute python tools/migration_test.py /caminho/godot /caminho/Sol.pck em uma compilação da 0.5.0. O script isola os dados em diretórios temporários.

A versão pública e o instalador só serão atualizados após aprovação.
