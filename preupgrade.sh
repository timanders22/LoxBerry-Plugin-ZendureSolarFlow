#!/bin/bash
# Zendure SolarFlow - preupgrade
# command <TEMPFOLDER> <NAME> <FOLDER> <VERSION> <BASEFOLDER>
# [upgrade_daten] Argumente des Installers festhalten - unten sichert der gemeinsame Baustein
# [upgrade_daten] upgrade_daten.sh (neben diesem Skript) den ganzen Datenordner.
UPGD_ORDNER="$3"; UPGD_WURZEL="$5"
[ -f "$(dirname "$0")/upgrade_daten.sh" ] || { echo "<FAIL> Der Baustein upgrade_daten.sh fehlt neben $(basename "$0") - das Paket ist unvollstaendig, nichts angefasst."; exit 2; }
# [upgrade_daten] Einstellungen und Dienstmerker festhalten; nach einem abgebrochenen Update zuerst dessen Stand herstellen.
. "$(dirname "$0")/upgrade_daten.sh" && upgrade_daten_anfang "$UPGD_ORDNER" "$UPGD_WURZEL" "$(dirname "$0")"

ARGV3=$3
ARGV5=$5
PFOLDER="${ARGV3:-zendure}"
# 05.11.2026: ein Ordnername mit "/" oder "." waere ein Pfad hinaus (dieselbe Formel wie MGiSmart und Govee).
case "$PFOLDER" in
    ''|.|..|*/*) echo "<FAIL> Unbrauchbarer Ordnername '$PFOLDER' - nichts angefasst."; exit 2 ;;
esac
# Wurzel, in dieser Reihenfolge (Regeln/06: ohne brauchbare Wurzel warnen
# statt vollziehen; dieselbe Regel wie bin/dienst.sh):
#   1. das fuenfte Argument - der Installer uebergibt dort die LoxBerry-Wurzel
#      (plugininstall.pl:1158 und :1577, am Geraet nachgesehen 17.09.2026),
#   2. $LBHOMEDIR, wenn darunter config/plugins und data/plugins liegen,
#   3. vom eigenen Ablageort aufwaerts das erste Verzeichnis mit
#      config/plugins, data/plugins UND config/system/general.json.
# Dieses Skript laeuft im Tempordner <home>/data/system/tmp/uploads/<name>
# (plugininstall.pl:343); Stufe 3 findet von dort <home>. Bis 0.9.24 blieb
# BASE ohne fuenftes Argument und ohne $LBHOMEDIR leer - alle Pfade begannen
# dann mit /data/ und /config/ (als root: Schreiben in /) -, und ein
# beliebiges Verzeichnis in $LBHOMEDIR galt als Wurzel. In WSL gemessen
# (Pruefung-ZendureSolarFlow-0.9.25/messe_haken.sh, Faelle V1, V2, V4).
# Ohne Wurzel wird jetzt nichts angelegt und nichts angehalten.
zd_wurzel_suchen() {
    zd_v=$(cd "$(dirname "$(readlink -f "$0")")" 2>/dev/null && pwd -P)
    zd_i=0
    while [ -n "$zd_v" ] && [ "$zd_v" != "/" ] && [ "$zd_i" -lt 8 ]; do
        if [ -d "$zd_v/config/plugins" ] && [ -d "$zd_v/data/plugins" ] \
           && [ -f "$zd_v/config/system/general.json" ]; then
            echo "$zd_v"
            return 0
        fi
        zd_v=$(dirname "$zd_v")
        zd_i=$((zd_i + 1))
    done
    return 1
}
BASE="${ARGV5:-}"
if [ -z "$BASE" ] || [ ! -d "$BASE" ]; then
    if [ -n "${LBHOMEDIR:-}" ] && [ -d "$LBHOMEDIR/config/plugins" ] \
       && [ -d "$LBHOMEDIR/data/plugins" ]; then
        BASE="$LBHOMEDIR"
    else
        BASE=$(zd_wurzel_suchen) || BASE=""
    fi
fi
if [ -z "$BASE" ]; then
    echo "<WARNING> Es wurde kein LoxBerry-Wurzelverzeichnis gefunden - keine Upgrade-Marke,"
    echo "<WARNING> kein Dienst angehalten, keine Zweitschrift angelegt."
    exit 2
fi

PID="$BASE/data/plugins/$PFOLDER/dienst.pid"
SKRIPT="$BASE/bin/plugins/$PFOLDER/zendure_dienst.php"

# ---- Die Upgrade-Marke, als ERSTES ----
#
# Zwischen der Neuanlage der Cron-Datei und postinstall.sh liegt am Geraet fast
# eine Minute (Regeln/06, "Der Minutentakt startet den Dienst MITTEN im
# Upgrade"). Der Sollmerker dieses Plugins liegt seit 0.9.9 NEBEN dem
# Datenordner und ueberlebt purge_installation - der Waechter startet den
# Dienst in dieser Luecke also tatsaechlich. Gemessen 18.09.2026 in WSL
# (Pruefung-ZendureSolarFlow-0.9.23/Pruefstaende/vorher.txt, Fall 3: ein
# Dienst, wo keiner erwartet war).
#
# Die Marke liegt NEBEN data/plugins/<ordner>, sonst nimmt purge_installation
# sie mit. Sie traegt die Unixzeit; bin/dienst.sh achtet sie, solange sie
# juenger als 3600 s ist.
#
# Als Erstes, noch vor dem Anhalten des Dienstes: das Anhalten wartet bis zu
# zehn Sekunden je Prozess, und in dieser Zeit kann der Minutentakt laufen.
MARKE="$BASE/data/plugins/$PFOLDER.upgrade_laeuft"
mkdir -p "$BASE/data/plugins" 2>/dev/null
# Gruppe 43 (0.9.38): lag die Marke schon vor diesem Lauf, ist ein Versuch DIESES Updates abgebrochen - dann bleibt
# eine vorhandene Update-Sicherung stehen (sie ist womoeglich der einzige Stand), siehe Update-Rettung unten.
ZD_MARKE_VORHER=0
[ -f "$MARKE" ] && ZD_MARKE_VORHER=1
if date +%s > "$MARKE" 2>/dev/null; then
    echo "<INFO> Upgrade-Marke gesetzt: $MARKE"
else
    # Ohne Marke wird die Luecke nicht gedeckt - das gehoert gesagt, nicht
    # verschwiegen. Abgebrochen wird deswegen nicht: der Zustand ohne Marke ist
    # genau der von 0.9.22, und der hat in der Messung nichts verloren.
    [ "$ZD_MARKE_VORHER" = 1 ] || rm -f "$MARKE" 2>/dev/null
    # 05.11.2026: ohne Marke haelt die Installation das Update fuer eine Neuinstallation und legt die Einstellungen beiseite; bis hierher nur eine Warnung.
    echo "<FAIL> Die Marke $MARKE liess sich nicht anlegen - die Aktualisierung wird abgebrochen,"
    echo "<FAIL> die bisherige Fassung bleibt unveraendert installiert."
    exit 2
fi
# ---------- Update-Schutz (05.11.2026, Bauart Govee 0.9.34) ----------
# plugininstall.pl bricht nur bei Rueckgabewert >1 vor purge_installation ab. Die Kopie entsteht als <Ziel>.neu.<pid>, traegt 0600,
# BEVOR Inhalt hineinkommt, wird mit cmp verglichen und erst dann per mv an ihren Platz gestellt: eine heile Sicherung bleibt heil.
ZS_FEHL=""
zs_hinlegen() {   # $1 Quelle, $2 Ziel
    [ -d "$2" ] && return 1
    zs_neu="$2.neu.$$"
    rm -f "$zs_neu" 2>/dev/null
    if { : > "$zs_neu"; } 2>/dev/null && chmod 600 "$zs_neu" 2>/dev/null \
       && cp "$1" "$zs_neu" 2>/dev/null && cmp -s "$1" "$zs_neu" \
       && mv -f "$zs_neu" "$2" 2>/dev/null; then
        return 0
    fi
    rm -f "$zs_neu" 2>/dev/null
    return 1
}
zs_schluss() {   # Fehlschlag gesammelt: Marke weg, Abbruch vor purge_installation
    [ -n "$ZS_FEHL" ] || return 0
    echo "<FAIL> Nicht gesichert:$ZS_FEHL - die Aktualisierung wird abgebrochen, damit der Purge die Originale nicht loescht."
    echo "<FAIL> Die bisherige Fassung bleibt installiert. Bitte Platz und Rechte unter config/plugins und data/plugins pruefen."
    [ "$ZD_MARKE_VORHER" = 1 ] || rm -f "$MARKE" 2>/dev/null
    exit 2
}

# Der Dienst wird NICHT ueber dienst.sh angehalten: "dienst.sh stop" entfernt
# den Sollmerker, und dann startet der minuetliche Waechter den Dienst nach
# dem Upgrade nicht wieder. Angehalten wird deshalb hier - aber nur der
# eigene Prozess.
#
# Gehoert diese Prozessnummer wirklich dem eigenen Dienst?
#
# Gemessen 18.09.2026 (Bestand-2026-09-18/klasse-F-nachmessung): ein fremder
# "sleep 600", dessen Nummer in der PID-Datei stand, wurde ungeprueft
# beendet - "<INFO> Laufender Dienst angehalten." -> "nachher: Koeder 5889
# IST TOT". Prozessnummern werden wiederverwendet; die PID-Datei kann aus
# einem abgestuerzten Lauf stammen, vom Installer ueberlebt haben oder von
# Hand gesetzt sein.
#
# Geprueft wird argumentweise ueber /proc/<pid>/cmdline, nicht ueber die
# ganze Befehlszeile: argv[0] muss ein PHP sein, argv[1] gegen den
# Arbeitsordner des Prozesses aufgeloest genau das eigene Dienstskript, und
# der Prozess muss dem erwarteten Benutzer gehoeren. "nano
# <pfad>/zendure_dienst.php" fuehrt den Pfad sonst ebenfalls als zweites
# Argument. Bauart: Midea2Lox 4.5.7 (eigener_dienst), APC-UPS 1.2.11
# (ap_ist_dienst); dieselbe Pruefung wie laeuft() in bin/dienst.sh.
zd_dienst_uid() {
    if [ "$(id -u)" = "0" ]; then
        id -u loxberry 2>/dev/null
    else
        id -u
    fi
}

zd_eigener_dienst() {   # $1 PID, $2 erwartete UID ("" = nicht pruefen)
    local a0 a1 wd ziel soll
    case "$1" in
        ''|*[!0-9]*) return 1 ;;
    esac
    { IFS= read -r -d '' a0 && IFS= read -r -d '' a1; } 2>/dev/null < "/proc/$1/cmdline" || return 1
    case "${a0##*/}" in
        php|php[0-9]|php[0-9].[0-9]|php[0-9].[0-9][0-9]) ;;
        *) return 1 ;;
    esac
    [ "${a1##*/}" = "zendure_dienst.php" ] || return 1
    if [ -n "$2" ]; then
        [ "$(stat -c %u "/proc/$1" 2>/dev/null)" = "$2" ] || return 1
    fi
    case "$a1" in
        /*) ziel=$a1 ;;
        *)  wd=$(readlink "/proc/$1/cwd" 2>/dev/null) || return 1
            ziel="${wd% (deleted)}/$a1" ;;
    esac
    ziel=$(readlink -f "$ziel" 2>/dev/null || echo "$ziel")
    soll=$(readlink -f "$SKRIPT" 2>/dev/null || echo "$SKRIPT")
    [ "$ziel" = "$soll" ]
}

# Den eigenen Dienst anhalten - erst den aus der PID-Datei, dann die, die an
# ihr vorbei laufen.
#
# Die PID-Datei kennt nur den Lauf, den dienst.sh zuletzt gestartet hat. Ein
# Dienst ohne PID-Datei war fuer dieses Skript bisher unsichtbar und lief
# waehrend des Upgrades weiter - mit offener Warteschlange und offenem
# Horcher. Gesucht wird mit derselben strengen Pruefung wie oben; wer nicht
# sagen kann, wem der Prozess gehoeren muesste, toetet ihn auch nicht.
zd_dienst_beenden() {   # $1 PID, $2 erwartete UID
    kill "$1" 2>/dev/null || true
    W=0
    while [ "$W" -lt 20 ] && kill -0 "$1" 2>/dev/null; do
        sleep 0.5
        W=$((W + 1))
    done
    # Vor dem KILL erneut nachsehen: nach zehn Sekunden kann die Nummer schon
    # einem anderen Programm gehoeren, und ein kill -9 an den Falschen laesst
    # sich nicht zuruecknehmen.
    if zd_eigener_dienst "$1" "$2"; then
        kill -9 "$1" 2>/dev/null || true
    fi
}

if [ -f "$PID" ]; then
    DPID=$(cat "$PID" 2>/dev/null)
    DUID=$(zd_dienst_uid)
    if zd_eigener_dienst "$DPID" "$DUID"; then
        zd_dienst_beenden "$DPID" "$DUID"
        rm -f "$PID"
        echo "<INFO> Laufender Dienst angehalten."
    else
        # Die PID-Datei bleibt NICHT liegen: sie zeigt nachweislich nicht auf
        # den eigenen Dienst, und der Waechter wuerde sie sonst weiter lesen.
        rm -f "$PID"
        echo "<INFO> Die PID-Datei zeigte nicht auf den eigenen Dienst - es wurde"
        echo "<INFO> kein Signal gesendet. Die Datei wurde entfernt."
    fi
fi

# Waisen: Dienste, die an der PID-Datei vorbei laufen.
DUID=$(zd_dienst_uid)
if [ -n "$DUID" ]; then
    for D in /proc/[0-9]*; do
        WPID=${D#/proc/}
        zd_eigener_dienst "$WPID" "$DUID" || continue
        zd_dienst_beenden "$WPID" "$DUID"
        echo "<INFO> Ein Dienst ohne PID-Datei wurde angehalten (PID $WPID)."
    done
else
    echo "<INFO> Der Dienstbenutzer ist unbekannt - nach Diensten ohne PID-Datei"
    echo "<INFO> wurde nicht gesucht."
fi
# Herrenlose Horcher aufraeumen, damit sie sich nicht doppeln.
#
# Argumentweise, nicht mit "pkill -f": das durchsucht die ganze Befehlszeile
# als Teilzeichenkette. Gemessen 18.09.2026 mit einem Koeder, der die
# Zeichenkette nur in seiner Befehlszeile trug - "nachher: Koeder 8945 IST
# TOT". Verglichen wird jetzt argv[0] (muss mosquitto_sub sein) gegen ein
# GANZES Argument "loxberry-<ordner>-<nummer>", so wie zd_horcher_starten()
# die Kennung vergibt, und der Prozess muss dem Dienstbenutzer gehoeren.
#
# Die Kennung traegt den ORDNERNAMEN. Bis 0.9.8 stand dort das feste Wort
# "zendure" - bei JEDER Installation. Ein Update von "zendure_01" erschlug
# damit den Horcher der Installation "zendure" gleich mit, und die las
# danach bis zu ihrem naechsten Dienstneustart kein MQTT mehr.
HUID=$(zd_dienst_uid)
for D in /proc/[0-9]*; do
    [ -r "$D/cmdline" ] || continue
    A0=$(tr '\0' '\n' < "$D/cmdline" 2>/dev/null | sed -n '1p')
    [ "${A0##*/}" = "mosquitto_sub" ] || continue
    [ -z "$HUID" ] || [ "$(stat -c %u "$D" 2>/dev/null)" = "$HUID" ] || continue
    tr '\0' '\n' < "$D/cmdline" 2>/dev/null \
        | grep -qxE "loxberry-$PFOLDER-[0-9]+" || continue
    kill "${D#/proc/}" 2>/dev/null || true
done

CF="$BASE/config/plugins/$PFOLDER/zendure.json"

# Die Zweitschrift wird nur mit einem Stand ueberschrieben, der das
# Aktionstoken traegt.
#
# Bis 0.9.22 stand hier ein unbedingtes "cp -p". Das ist derselbe Fehler wie
# in zd_config() (Klasse A, gemessen 18.09.2026): eine ABGESCHNITTENE
# zendure.json ist vorhanden und nicht leer, "[ -f ]" trifft also zu - und
# damit ging der einzige Rueckweg zum Aktionstoken beim naechsten Upgrade
# verloren. Geprueft wird deshalb nach INHALT, nicht nach Form: die Datei
# muss sich als JSON-Objekt lesen lassen UND ein nicht leeres aktionstoken
# fuehren. Ohne PHP wird NICHT ueberschrieben - eine alte Zweitschrift zu
# behalten ist die harmlose Richtung.
zd_traegt_token() {
    command -v php >/dev/null 2>&1 || return 1
    php -r '$d = json_decode((string) @file_get_contents($argv[1]), true);
            $t = (is_array($d) && isset($d["aktionstoken"])) ? trim((string) $d["aktionstoken"]) : "";
            exit($t === "" ? 1 : 0);' "$1" 2>/dev/null
}

if [ -f "$CF" ] && zd_traegt_token "$CF"; then
    # chmod nach cp -p (Befund I4, 29.09.2026): cp -p bringt die Rechte der
    # Quelle mit, bis 0.9.27 stand die Zweitschrift dann auf 644.
    if ! zs_hinlegen "$CF" "$BASE/config/plugins/$PFOLDER.backup.json"; then
        echo "<WARNING> Die Konfiguration liess sich nicht sichern."
        ZS_FEHL="$ZS_FEHL zendure.json"
    fi
elif [ -f "$CF" ]; then
    # Eine Datei ohne Token, die aber etwas traegt (abgeschnitten), wird
    # nicht verloren (Befund I6, 29.09.2026): bis 0.9.27 war sie nach dem
    # Update fort, wenn es keine Zweitschrift gab, und die Warnung nannte
    # eine Zweitschrift, die es nicht gab.
    ZD_REST=$(tr -d ' \t\n\r' < "$CF" 2>/dev/null)
    if [ -n "$ZD_REST" ] && [ "$ZD_REST" != "{}" ] && [ "$ZD_REST" != "[]" ]; then
        ZD_KAPUTT="$BASE/config/plugins/$PFOLDER.zendure.json.kaputt.$(date +%Y%m%d_%H%M%S)"
        if ( umask 077 && cp "$CF" "$ZD_KAPUTT" ) 2>/dev/null; then
            chmod 0600 "$ZD_KAPUTT" 2>/dev/null
            echo "<WARNING> Die Konfiguration traegt kein lesbares Aktionstoken. Sie wurde"
            echo "<WARNING> beiseitegelegt: $ZD_KAPUTT"
        else
            echo "<WARNING> Die Konfiguration traegt kein lesbares Aktionstoken und liess sich"
            echo "<WARNING> nicht beiseitelegen ($ZD_KAPUTT)."
        fi
    fi
    if [ -f "$BASE/config/plugins/$PFOLDER.backup.json" ]; then
        echo "<WARNING> Die Konfiguration traegt kein Aktionstoken - die vorhandene"
        echo "<WARNING> Zweitschrift bleibt unveraendert stehen."
    else
        echo "<WARNING> Die Konfiguration traegt kein Aktionstoken, und es gibt keine"
        echo "<WARNING> Zweitschrift, aus der sie zurueckgespielt werden koennte."
    fi
fi
# ---------- Gruppe 43 (0.9.38): die Befehlsbruecke anhalten ----------
# Bauform Marstek Venus E 1.1.25: vor dem Austausch von bin/ und data/; nach der Marke startet der Minutentakt sie in
# der Luecke nicht neu. postinstall.sh startet sie danach, wenn der Haken an ist.
BBSH="$BASE/bin/plugins/$PFOLDER/befehlsbruecke.sh"
if [ -f "$BBSH" ]; then
    if timeout 40 bash "$BBSH" stop >/dev/null 2>&1; then
        echo "<OK> Befehlsbruecke fuer das Update angehalten."
    else
        echo "<WARNING> Die Befehlsbruecke liess sich nicht anhalten - der Installer tauscht sie trotzdem aus."
    fi
fi

# ---------- Gruppe 43 (0.9.38): Update-Rettung aller Laufzeitdateien ----------
# plugininstall.pl ruft beim Upgrade purge_installation und entfernt data/plugins/<ordner>/ vollstaendig. Verlauf,
# Energiezaehler und Sollmerker liegen seit 0.9.9 im Bestandsordner daneben; bis 0.9.37 gingen dagegen Sollmerker
# (soll.json), Ergebnis des Satz-Assistenten, Lebenszeichen-Zaehler (.takt), Merker der Schreiber-Wache, Meldebremsen
# und - neu - der Zustand der Anbieterregel bei jedem Update verloren. Sie gehen NEBEN den Ordner
# ($PFOLDER.upgrade_sicherung); postinstall.sh holt sie bei vorhandener Marke zurueck (was neu schon da ist, gilt).
# EINE Liste mit postinstall.sh: ZD_RETTEN. Eine Sicherung aus einem FRUEHEREN Vorgang wird zuerst weggeraeumt -
# ausser die Marke lag schon (abgebrochener Versuch dieses Updates).
ZD_RETTEN="soll.json satztest.json suche.json .takt .befund haus_anbieter.json haus_quellen.json haus_sitzung.json .mqtt_dienstaussage_geraeumt .meld_* .wache_* schreiber_geraet*.json"
ZD_SICHER="$BASE/data/plugins/$PFOLDER.upgrade_sicherung"
ZD_DATEN="$BASE/data/plugins/$PFOLDER"
if [ "$ZD_MARKE_VORHER" = "0" ] && { [ -e "$ZD_SICHER" ] || [ -L "$ZD_SICHER" ]; }; then
    case "$ZD_SICHER" in
        */data/plugins/?*.upgrade_sicherung) rm -rf "${ZD_SICHER:?}" 2>/dev/null ;;
    esac
    if [ -e "$ZD_SICHER" ] || [ -L "$ZD_SICHER" ]; then
        echo "<FAIL> Eine Update-Sicherung aus einem frueheren Vorgang liess sich nicht entfernen: $ZD_SICHER"
        echo "<FAIL> postinstall.sh spielte sie sonst zurueck. Dieses Skript endet mit Rueckgabewert 2."
        rm -f "$MARKE" 2>/dev/null
        exit 2
    fi
    echo "<INFO> Eine Update-Sicherung aus einem frueheren Vorgang wurde entfernt: $ZD_SICHER"
fi
if [ -d "$ZD_DATEN" ]; then
    mkdir -p "$ZD_SICHER" 2>/dev/null && chmod 700 "$ZD_SICHER" 2>/dev/null
    ZD_OK=1
    ZD_NAMEN=""
    for ZD_M in $ZD_RETTEN; do
        for ZD_Q in "$ZD_DATEN"/$ZD_M; do
            [ -f "$ZD_Q" ] && [ ! -L "$ZD_Q" ] || continue
            cp -p "$ZD_Q" "$ZD_SICHER/" 2>/dev/null
            cmp -s "$ZD_Q" "$ZD_SICHER/$(basename "$ZD_Q")" || ZD_OK=0
            ZD_NAMEN="$ZD_NAMEN $(basename "$ZD_Q")"
        done
    done
    if [ "$ZD_OK" = "1" ]; then
        [ -n "$ZD_NAMEN" ] && echo "<INFO> Fuer das Update gesichert:$ZD_NAMEN."
    else
        echo "<WARNING> Nicht alle Laufzeitdateien liessen sich sichern ($ZD_SICHER)."
        ZS_FEHL="$ZS_FEHL Laufzeitdateien"
    fi
fi

echo "<OK> preupgrade abgeschlossen."

# ==== NETZ-EINSTELLUNGEN-UPDATE (automatisch eingefuegt, nicht doppeln) ====
# Zweitschrift NEBEN den Konfigurationsordner, zusaetzlich zur bisherigen
# Sicherung. Grund: der Installer kopiert config/* aus dem Archiv ueber
# config/plugins/<ordner> (plugininstall.pl Zeile 899, cp -r ohne -n) und
# ueberschreibt dabei die Datei des Nutzers. Bisher haing die Rettung allein
# an postupgrade.sh. Laeuft das aus irgendeinem Grund nicht durch, greift
# jetzt postinstall.sh auf diese Zweitschrift zu - sie liegt ausserhalb des
# ueberschriebenen Ordners und wird vom Installer nicht angefasst.
# Dieselbe Wurzel wie oben (bis 0.9.24 hier eigens "${5:-$LBHOMEDIR}";
# ohne fuenftes Argument fehlte dann die Wurzel, Fall I5 bzw. V4b in
# Pruefung-ZendureSolarFlow-0.9.25/messe_haken.sh).
NETZ_BASE="$BASE"
NETZ_PDIR="${3:-zendure}"
NETZ_CFG="$NETZ_BASE/config/plugins/$NETZ_PDIR"
# "[ -s ]" heisst nur "nicht leer" und ist zu schwach (Regeln/05): eine
# abgeschnittene Datei ist nicht leer. Derselbe Inhaltsentscheid wie oben.
if [ -f "$NETZ_CFG/zendure.json" ] && zd_traegt_token "$NETZ_CFG/zendure.json"; then
    if zs_hinlegen "$NETZ_CFG/zendure.json" "$NETZ_BASE/config/plugins/$NETZ_PDIR.backup.zendure.json"; then
        echo "<INFO> Zweitschrift der Einstellungen angelegt."
    else
        echo "<WARNING> Die Zweitschrift der Einstellungen liess sich nicht anlegen."
        ZS_FEHL="$ZS_FEHL zendure.json"
    fi
else
    echo "<INFO> Keine Konfiguration mit Aktionstoken - die Zweitschrift bleibt, wie sie ist."
fi

zs_schluss
# befehle/ und antworten/ ueberleben das Update bewusst nicht: die Befehlsbruecke legt befehle/ samt
# Optionsdatei beim Start neu an, postinstall.sh beide Ordner leer (Regeln/06, Entscheidung des Hausherrn
# 15.11.2026). Alles andere im Datenordner traegt der Baustein unten ueber das Update.
UPGD_OHNE="befehle antworten"
# [upgrade_daten] Gemeinsamer Baustein (Werkzeuge/gemeinsam/upgrade_daten.sh): den ganzen Datenordner
# [upgrade_daten] neben den Ordner sichern; misslingt das, bricht die Aktualisierung mit Rueckgabe 2 ab.
if [ -f "$(dirname "$0")/upgrade_daten.sh" ] && . "$(dirname "$0")/upgrade_daten.sh"; then
    upgrade_daten_sichern "$UPGD_ORDNER" "$UPGD_WURZEL" || exit 2
else
    echo "<FAIL> Der Baustein upgrade_daten.sh fehlt neben $(basename "$0") - die Aktualisierung wird abgebrochen,"
    echo "<FAIL> die bisherige Fassung bleibt installiert."
    exit 2
fi
exit 0
