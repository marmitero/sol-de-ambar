# Validação da 0.5.1 • Catálogo

Pressione P na aventura. Alterne as seis categorias com Anterior e Próximo e selecione cada raridade. As faixas dos atributos secundários representam valores possíveis. A peça possuída e os primeiros oito caracteres do seu identificador aparecem abaixo da prévia.

São três definições de item por categoria, sem novas malhas 3D. O perfil ganha seis peças comuns vinculadas. A prévia não gera itens extras. A troca de equipamento e os efeitos no combate ficam para a 0.5.2. O saque fica para a 0.5.3.

1. Confira nome, saldo, nível e maestria. Registre os códigos das peças.
2. Feche e abra novamente. Os mesmos seis códigos devem permanecer.
3. Confira a mochila com I, o mapa com M e o tempo da esquiva.
4. O perfil2.json usa esquema 2. A migração prefere perfil.json da 0.5.0 e depois vale1.json. O original fica preservado. Versões anteriores não recebem alterações feitas após a migração.

Para testar em Linux, execute python tools/validate51.py /caminho/godot /caminho/Sol.pck. O teste migration_test.py é específico da versão anterior.
