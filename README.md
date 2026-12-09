# CYBER DASH

**Desenvolvido por Otalona** ([Otalona33](https://github.com/Otalona33)).

Corrida infinita 3D neon para Android, feita em **Godot 4.7.2**.

Desvie de obstáculos, colete moedas, atire nos bloqueios e nos rivais,
troque de distrito a cada 24 segundos e sobreviva o máximo que puder.
Tudo fictício: veículos, marcas e cidades são inventados — nada de
nomes, personagens ou marcas reais.

> **Origem:** porte completo da versão libGDX (Neon Dash 3D 1.6.0/1.7.0)
> para Godot, com o mesmo núcleo de regras e visual neon polido desde
> a primeira versão. O nome e a logo são novos: **Cyber Dash**.

## O que está no jogo

- **Menu** com a logo do Cyber Dash, slogan “DESVIE • COLETE •
  SOBREVIVA”, recorde, botão “TOQUE PARA JOGAR” e garagem.
- **Corrida endless runner 3D** com 3 faixas: trocar de faixa
  (setas/A-D ou arrastar), pular (Espaço/Cima/W ou toque), desviar.
- **Obstáculos com textura**: caixas baixas (dá pra pular), barreiras
  altas listradas, Sentinela (desliza entre as faixas), Muralha (bloqueia
  2 faixas) e zigue-zague. Velocidade e frequência aumentam com o tempo.
- **Moedas** (+25 pontos cada) em fileiras na faixa livre.
- **6 distritos** com céu, cor neon, prédios e névoa próprios, trocando
  a cada 24 s: Metro Neon, Vale Cristal, Porto Cibernético,
  Cidade Aurora, Zona Industrial e Jardim Vertical.
- **Poderes** (5): Escudo (8 s), Ímã (10 s), 2X Pontos (10 s),
  Câmera Lenta (6 s, mundo a 55%), Estrela (6 s, invencível e destrói
  obstáculos). Contadores na tela.
- **Botão ATIRAR** (canto inferior direito, ou tecla F): projétil de
  neon destrói obstáculos (+25 pontos) e faz rivais rodopiarem por 2 s.
  Recarga de 0,35 s.
- **3 rivais** (Kart Tucano, Compacto Brisa 1.0, Esportivo Falcão GT)
  que trocam de faixa, com rubber-banding leve e **posição ao vivo no
  HUD (1º–4º)**.
- **Caixas de item “?”**: dão um poder aleatório ao passar por elas.
- **Garagem** com 4 veículos detalhados (veja abaixo) e 4 cores de
  pintura, compráveis com moedas e salvas no aparelho.
- **Música**: tema calmo no menu e tema energético na corrida, em loop,
  com botão SOM/MUDO (tecla M).
- **Câmera cinematográfica baixa** atrás do veículo, com FOV que abre
  com a velocidade, inclinação nas trocas de faixa e balanço suave.
- **Pista com curvas e ladeiras**: a pista serpenteia e sobe/desce;
  pista com textura de asfalto, trilhos de neon, arcos de neon,
  prédios com janelas acesas, partículas de velocidade e névoa.
- **Fim de jogo** com pontos, recorde e moedas ganhas; **pausa** (Esc
  ou botão II) com continuar/recomeçar.
- **Recorde e progresso salvos** no aparelho (`user://cyber-dash.cfg`).

## Os veículos (garagem)

Veículos construídos peça por peça com primitivas do Godot
(carroceria, cabine/cockpit com vidro, rodas com calota, aerofólio,
faróis, faixa de neon, escapamento, materiais com brilho) — dá pra
reconhecer cada um de longe na corrida:

| Veículo | Marca fictícia | Preço | Característica |
|---|---|---|---|
| Nave Cometa | ÓRBITA | grátis | Equilíbrio total, a clássica |
| Kart Tucano | TUCANO | grátis | Troca de faixa mais rápida (16/s) |
| Compacto Brisa 1.0 | BRISA MOTORS | 150 moedas | Esperto e confiável |
| Esportivo Falcão GT | FALCÃO | 300 moedas | O mais rápido (1,08×) |

Cores de pintura: Turquesa (grátis), Violeta (60), Magenta (120),
Dourado (200). A estrutura (`src/vehicle_factory.gd` +
`src/vehicle_data.gd`) aceita novos veículos e rivais com visuais
próprios — é só adicionar uma entrada na tabela e um construtor.

## Controles

| Ação | Teclado | Toque |
|---|---|---|
| Trocar de faixa | ← → / A D | Arrastar para o lado |
| Pular | Espaço / ↑ / W | Toque na tela |
| Atirar | F | Botão ATIRAR |
| Pausa | Esc | Botão II |
| Mudo | M | Botão SOM/MUDO |

## Estrutura do projeto

```
Cyber Dash/
├── project.godot            # Config: Godot 4.7, GL Compatibility, retrato 720×1280
├── main.tscn                # Cena principal (mundo, câmera, luz, HUD, música)
├── export_presets.cfg       # Exportação Android (APK, com.otalona.cyberdash)
├── src/
│   ├── main.gd              # Estados, câmera, entrada, ciclo da corrida
│   ├── game_data.gd         # Regras: faixas, distritos, poderes, curvas/ladeiras
│   ├── vehicle_data.gd      # Tabela de veículos (nomes, marcas, preços)
│   ├── vehicle_factory.gd   # Veículos detalhados em primitivas + sombra
│   ├── track.gd             # Pista, prédios, arcos, partículas, céu/névoa
│   ├── textures.gd          # Texturas procedurais (asfalto, janelas, caixa, perigo)
│   ├── player.gd            # Faixa, pulo, sombra, troca de veículo
│   ├── spawner.gd           # Ondas, moedas, poderes, caixas, rivais, tiros
│   ├── hud.gd               # Splash, menu, HUD, pausa, fim de jogo, garagem
│   ├── save_data.gd         # Recorde, moedas, desbloqueios (ConfigFile)
│   └── music_manager.gd     # Música de menu/corrida + mudo
├── assets/
│   ├── logo/cyber-dash-logo.png
│   ├── fonts/               # Orbitron 700 + Chakra Petch 600 (OFL)
│   ├── music/               # Menu e corrida (musica original Neon Dash Sound)
│   └── background-neon-city.jpg
├── .github/workflows/godot-android.yml   # CI: importa, exporta APK, publica artefato
└── ASSET_CREDITS.md
```

## Como jogar / testar

### No editor do Godot
1. Abra o projeto no Godot 4.7.2.
2. Rode a cena principal (`main.tscn`, F6).
3. Splash (2 s) → menu → “TOQUE PARA JOGAR” → corrida.

### Teste automático headless (sem Android SDK)
```bash
./Godot_v4.7.2-stable_linux.x86_64 --headless -- --autotest
```
Roda ~30 s de corrida simulada (um bot desvia, pula e atira) e imprime
o resumo no final. Sai com código 0 se tudo rodar sem erro.

### Exportar o APK (CI)
O workflow `.github/workflows/godot-android.yml` baixa o Godot 4.7.2 e
os templates de exportação, importa o projeto, exporta o APK release
e publica o artefato `Cyber-Dash-debug-APK`. Não há keystore nem
templates commitados no repositório.

## Regras (espelhadas da versão libGDX)

- 3 faixas em x = −2,1 / 0 / +2,1; jogador em z = 1,1.
- Velocidade: `mín(23; 11,5 + tempo×0,11 + distrito×0,55) × fator do veículo`.
- Pontos: 10/s (20/s com 2X); moeda +25; obstáculo destruído +25.
- Pulo: 0,68 s, altura máx. 1,62; obstáculo baixo é pulável se a altura
  do jogador > 0,88.
- Ondas a cada `máx(0,78; 1,2 − tempo×0,0025) + aleatório×0,32` s.
- Distritos mudam a cada 24 s.
- Sem copiar nada de Mario Kart ou de marcas reais: rivais, nomes e
  marcas são todos fictícios.

## Ideias futuras (fora desta versão)

- DLC Brasil / DLC de países (novos distritos e veículos temáticos).
- Músicas originais compostas (eletrônico/synthwave moderno) no lugar
  das faixas CC-BY atuais.
- Novos veículos e rivais na garagem.

## Licenças

Ver `ASSET_CREDITS.md`.
