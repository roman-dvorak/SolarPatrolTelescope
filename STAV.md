# Stav systému sluneční patroly

Poslední aktualizace: 8. 12. 2026

## Co běží

| Uzel | Stav | Poznámka |
|---|---|---|
| `mount` | běží | spuštěn ručně (`restart_mount.sh`), mimo `roslaunch` |
| `keyboard` | běží | spuštěn ručně, mimo `roslaunch` |
| `telescope_1` (objektiv Ha) | běží | spuštěn ručně, mimo `roslaunch` |
| `telescope_2` (objektiv Wl) | **neodpovídá** | elektronika na I2C adrese `0x2a` nekomunikuje, viz níže |
| `patrola_caps`, `pymlab_bridge`, web, rosbridge | běží | pod `roslaunch` |

Po příštím zapnutí PC se všechny uzly spustí standardně přes `start.sh` a `roslaunch`.

## Funkce doplněné 8. 12. 2026

- **Hlídání výšky Slunce:** uzel `mount` počítá polohu Slunce (ALT/AZ, RA/DEC, topic `/mount/sun`).
  Pod nastaveným limitem vypne hodinový stroj a automatické otáčení kopule a nedovolí je zapnout.
  Ruční pohyby fungují dál. Limit se nastavuje na webu (záložka Montáž), hodnota -90 hlídání vypne.
- **Restart uzlu `mount`** bez vypnutí PC a bez kalibrace: `src/scripts/restart_mount.sh`
  (`--calibrate` s kalibrací, `--reinit-motors` s plnou inicializací řadičů).
- **Kalibrace montáže** hýbe jen osou DEC. RA je nekonečná osa.
- **Poloha DEC, clony a ostření** se dopočítává, protože čtení polohy z řadičů je poškozené
  (podrobnosti v `AGENTS.md`).
- **Go To Center:** osa DEC dojede do středu rozsahu (poloha po kalibraci).
- **Web:** přehledová stránka, ovládání z přehledu (po přihlášení), webová klávesnice podle
  fyzického ovladače, české popisky a nápovědy, okno „O systému AROM“.

## Známé problémy

- **Objektiv Wl (`telescope_2`) nekomunikuje.** Uzel při startu hlásí `i2c problem` a čeká na motor
  ostření. Data z něj nechodila už před úpravami z 8. 12. Je potřeba zkontrolovat elektroniku
  a kabeláž (I2C-SPI převodník na adrese `0x2a`).
- **Čtení polohy z řadičů motorů je poškozené** (ztrácí nejvyšší bit každého bajtu). Uzly to
  obcházejí dopočtem; příčina opravená není.
- **Údaj rychlosti motoru clony** se čte nenulový i v klidu; stav pohybu se proto bere z příznaku
  `MOT_STATUS`.
- **RA motor** se nekalibruje a jeho poloha se nesleduje. Klávesa „RA: střed“ na ovladači proto
  nemá praktický význam.
- **Klávesa „DEC: střed“** na ovladači jede na polohu `home` z `config/mount.json` (17000 kroků),
  ne na střed rozsahu; na střed jede tlačítko Go To Center na webu.

## Zatím nevyzkoušeno na montáži

- blokování zapnutí hodinového stroje a automatiky kopule pod limitem výšky Slunce
- kalibrace jen v ose DEC
- dojezd tlačítkem Go To Center
- automatické znovuspuštění uzlu `mount` pod `roslaunch` (respawn)
- sledování polohy DEC při delším pojezdu přes celý rozsah

## Co je potřeba udělat

- Změnit heslo uživatele `odroid` nebo vypnout přihlašování heslem v SSH. Na PC byly stopy
  SSH botnetu (cizí klíč v `authorized_keys`, úlohy v crontabu); odstraněno 8. 12. 2026.
- Potvrdit souřadnice observatoře v `config/mount.json` (`site.lat`, `site.lon`); teď je tam
  odhad pro Ondřejov.
- Odstranit ladicí výpis otisku hesla při přihlášení ve webu (`arom-web_ui`, `handler/base.py`).
- Docker na PC je zastavený a nespouští se; kontejnery a obraz `robozor/arom_core` zůstaly.

## Kde co je

- Řídicí uzly a jejich webové šablony: tento repozitář, větev `ASU_SPS`
- Web: `/home/odroid/repos/arom-web_ui`, větev `ASU_SPS`
- Konfigurace a živý stav: `config/` (odkaz `/home/odroid/config`)
- Logy ručně spuštěných uzlů: `/storage/log/mount.log`, `keyboard.log`, `telescope_1.log`, `telescope_2.log`
- Správa systému: AstroMeters, https://astrometers.eu
