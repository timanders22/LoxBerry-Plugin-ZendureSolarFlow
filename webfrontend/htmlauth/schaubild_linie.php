<?php
/** Schaubild der Linie: was gezeigt und bedient wird. Zeichnen, Pruefen und Senden macht schaubild.php. */
if (!function_exists('zd_config')) {
    $zd_bild_ort = basename(dirname(__DIR__)) === 'plugins' ? dirname(__DIR__, 3) . '/html/plugins/' . basename(__DIR__) : dirname(__DIR__) . '/html';
    require_once $zd_bild_ort . '/zd_lib.php';
}
if (PHP_SAPI !== 'cli' && realpath((string) $_SERVER['SCRIPT_FILENAME']) === realpath(__FILE__)) { http_response_code(403); exit; }

if (!function_exists('zd_schaubild')) {

/** Verlauf der letzten 24 Stunden: Liste von array(Zeit, Ladestand, Leistung); fehlende Werte sind null. */
function zd_schaubild_verlauf($nr)
{
    $aus = array();
    $ab = time() - 86400;
    foreach (array(date('Ymd', $ab), date('Ymd')) as $tag) {
        $f = zd_paths()['verlaufdir'] . '/geraet' . (int) $nr . '_' . $tag . '.csv';
        foreach (is_file($f) ? (@file($f, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) ?: array()) : array() as $z) {
            $c = explode(';', $z);
            if (count($c) < 2 || !is_numeric($c[0]) || (int) $c[0] < $ab) { continue; }
            $aus[] = array((int) $c[0], is_numeric($c[1]) ? (float) $c[1] : null, isset($c[2]) && is_numeric($c[2]) ? (float) $c[2] : null);
        }
    }
    return $aus;
}

function zd_schaubild_zustand($batp)
{
    if ($batp === null) { return ''; }
    if (abs($batp) <= 20) { return zd_t('BILD.RUHT'); }
    return sprintf(zd_t($batp > 0 ? 'BILD.LAEDT' : 'BILD.ENTLAEDT'), schaubild_zahl(abs($batp), 0, zd_schaubild_linie()));
}

function zd_schaubild_adresse(array $w, array $c)
{
    return trim((string) $c['aktionstoken']) === '' ? '' : str_replace('%7Bw%7D', '{w}', zd_endpunkt_url($w + array('von' => 'loxone')));
}

function zd_schaubild()
{
    $c = zd_config(false);
    $lox = zd_loxone();
    $alle = zd_werte_jetzt($c);
    $schutz = !empty($c['schutz_ein']);
    $zahl = function ($w, $k) { return isset($w[$k]) && is_numeric($w[$k]) ? $w[$k] + 0 : null; };
    $geraete = zd_geraete();
    $frisch = array();
    $weg = array();
    $ringe = array();
    $soc = array();
    $watt = array();
    $karten = array();
    $regler = array();
    foreach ($geraete as $nr => $g) {
        $w = isset($alle[$nr]) ? $alle[$nr] : (isset($alle[(string) $nr]) ? $alle[(string) $nr] : array());
        $ok = !empty($w['ok']);
        if ($ok) { $frisch[$nr] = $w; } else { $weg[] = $g['name']; }
        $batp = $ok ? $zahl($w, 'batp') : null;
        $stand = $ok ? $zahl($w, 'soc') : null;
        $u = $schutz ? (int) $c['schutz_soc_min'] : $zahl($w, 'soc_min');
        $o = $schutz ? (int) $c['schutz_soc_max'] : $zahl($w, 'soc_max');
        $marken = array();
        if ($u !== null) { $marken[] = array('name' => zd_t($schutz ? 'BILD.SCHUTZ_UNTEN' : 'BILD.GERAET_UNTEN'), 'wert' => $u); }
        if ($o !== null) { $marken[] = array('name' => zd_t($schutz ? 'BILD.SCHUTZ_OBEN' : 'BILD.GERAET_OBEN'), 'wert' => $o); }
        $ringe[] = array('name' => $g['name'], 'wert' => $stand, 'einheit' => '%', 'min' => 0, 'max' => 100, 'unter' => $ok ? zd_schaubild_zustand($batp) : zd_t('BILD.WEG'),
            'art' => $stand === null ? 'grau' : ($u !== null && $stand < $u ? 'warn' : 'gut'), 'marken' => $marken);
        $s = array();
        $l = array();
        foreach (zd_schaubild_verlauf($nr) as $p) { $s[] = array($p[0], $p[1]); $l[] = array($p[0], $p[2]); }
        if ($s) { $soc[] = array('name' => $g['name'], 'punkte' => $s); $watt[] = array('name' => $g['name'], 'punkte' => $l); }

        $so = zd_soll_lesen($nr);
        $soll = null;
        if (isset($so['aktion'], $so['wert']) && in_array($so['aktion'], array('laden', 'entladen', 'aus'), true)) {
            $soll = $so['aktion'] === 'entladen' ? -(int) $so['wert'] : (int) $so['wert'];
        }
        $werte = array(array(zd_t('BILD.SOLL'), $soll === null ? '–' : schaubild_mit($soll, array('einheit' => 'W'), zd_schaubild_linie())));
        foreach (array('grenze_aus' => 'BILD.GRENZE_AUS', 'grenze_ein' => 'BILD.GRENZE_EIN') as $k => $t) {
            if ($zahl($w, $k) !== null) { $werte[] = array(zd_t($t), schaubild_mit($zahl($w, $k), array('einheit' => 'W'), zd_schaubild_linie())); }
        }
        $vor = $nr > 1 ? $nr . '/' : '';
        $sch = max(1, (int) $c['schrittweite']);
        $rk = array('leistung_' . $nr, 'aus_' . $nr);
        $regler[] = array('id' => 'leistung_' . $nr, 'name' => zd_t('BILD.R_LEISTUNG'), 'befehl' => $vor . 'leistung', 'min' => -$g['max_entladen'], 'max' => $g['max_laden'], 'schritt' => $sch, 'einheit' => 'W',
            'wert' => $soll, 'anfang' => 0, 'hilfe' => zd_t('BILD.H_LEISTUNG'), 'frage' => sprintf(zd_t('BILD.F_LEISTUNG'), $g['name']),
            'http' => zd_schaubild_adresse(array('aktion' => 'leistung', 'geraet' => $nr, 'watt' => '{w}'), $c));
        $regler[] = array('id' => 'aus_' . $nr, 'name' => zd_t('BILD.R_AUS'), 'befehl' => $vor . 'aus', 'rueckmeldung' => false, 'frage' => sprintf(zd_t('BILD.F_AUS'), $g['name']),
            'http' => zd_schaubild_adresse(array('aktion' => 'aus', 'geraet' => $nr), $c));
        foreach (count($geraete) <= 2 ? array('socmin' => 'soc_min', 'socmax' => 'soc_max') : array() as $b => $k) {
            $rk[] = $b . '_' . $nr;
            $regler[] = array('id' => $b . '_' . $nr, 'name' => zd_t('BILD.R_' . strtoupper($b)), 'befehl' => $vor . $b, 'einheit' => '%', 'wert' => $zahl($w, $k), 'rueckmeldung' => false,
                'hilfe' => zd_t('BILD.H_GERAET'), 'http' => zd_schaubild_adresse(array('aktion' => $b, 'geraet' => $nr, 'prozent' => '{w}'), $c));
        }
        $karten[] = array('name' => $g['name'], 'text' => $ok ? zd_schaubild_zustand($batp) : zd_t('BILD.WEG'), 'lage' => !$ok ? 'weg' : ($batp !== null && abs($batp) > 20 ? 'an' : 'aus'), 'werte' => $werte, 'regler' => $rk);
    }

    $su = $frisch ? zd_summe($frisch, $geraete) : array('pv' => null, 'haus' => null, 'netz' => null, 'batp' => null, 'soc' => null);
    $ganz = count($frisch) === 1 ? $zahl(reset($frisch), 'soc') : $su['soc'];
    $teile = array();
    $teile[] = array('art' => 'fluss', 'id' => 'fluss', 'titel' => zd_t('BILD.T_FLUSS'), 'text' => zd_t('BILD.X_FLUSS'), 'leer' => zd_t('BILD.LEER_GERAET'), 'schwelle' => 5,
        'knoten' => !$geraete ? array() : array(
            array('id' => 'pv', 'name' => zd_t('BILD.PV'), 'platz' => array(50, 20), 'symbol' => 'sonne', 'wert' => $su['pv'], 'einheit' => 'W'),
            array('id' => 'netz', 'name' => zd_t('BILD.NETZ'), 'platz' => array(14, 76), 'symbol' => 'netz', 'wert' => $su['netz'], 'einheit' => 'W', 'unter' => zd_t('BILD.BEZUG')),
            array('id' => 'speicher', 'name' => zd_t('BILD.SPEICHER'), 'platz' => array(50, 76), 'symbol' => 'speicher', 'wert' => $ganz !== null ? $ganz : $su['batp'], 'einheit' => $ganz !== null ? '%' : 'W', 'unter' => zd_schaubild_zustand($su['batp']), 'art' => $frisch ? 'gut' : 'grau'),
            array('id' => 'haus', 'name' => zd_t('BILD.HAUS'), 'platz' => array(86, 76), 'symbol' => 'haus', 'wert' => $su['haus'], 'einheit' => 'W', 'unter' => zd_t('BILD.ABGABE'))),
        'kanten' => array(
            array('von' => 'pv', 'nach' => 'speicher', 'wert' => $su['pv'], 'einheit' => 'W'),
            array('von' => 'netz', 'nach' => 'speicher', 'wert' => $su['netz'], 'einheit' => 'W'),
            array('von' => 'speicher', 'nach' => 'haus', 'wert' => $su['haus'], 'einheit' => 'W')));
    $teile[] = array('art' => 'ring', 'id' => 'ladestand', 'titel' => zd_t('BILD.T_RING'), 'ringe' => $ringe, 'leer' => zd_t('BILD.LEER_GERAET'));
    $teile[] = array('art' => 'verlauf', 'id' => 'soc', 'titel' => zd_t('BILD.T_SOC'), 'text' => zd_t($schutz ? 'BILD.X_SOC' : 'BILD.X_SOC_AUS'), 'einheit' => '%', 'min' => 0, 'max' => 100, 'reihen' => $soc, 'leer' => zd_t('BILD.LEER_VERLAUF'),
        'linien' => array(array('name' => zd_t('BILD.SCHUTZ_UNTEN'), 'wert' => (int) $c['schutz_soc_min'], 'art' => $schutz ? 'warn' : 'grau', 'regler' => 'schutz_soc_min'),
                          array('name' => zd_t('BILD.SCHUTZ_OBEN'), 'wert' => (int) $c['schutz_soc_max'], 'art' => $schutz ? 'warn' : 'grau', 'regler' => 'schutz_soc_max')));
    $eins = count($geraete) === 1;
    $tot = (int) $c['totband_w'];
    $teile[] = array('art' => 'verlauf', 'id' => 'leistung', 'titel' => zd_t('BILD.T_WATT'), 'text' => zd_t('BILD.X_WATT'), 'einheit' => 'W', 'reihen' => $watt, 'leer' => zd_t('BILD.LEER_VERLAUF'),
        'linien' => $eins ? array(array('name' => zd_t('BILD.MAX_LADEN'), 'wert' => $geraete[1]['max_laden'], 'art' => 'grau'), array('name' => zd_t('BILD.MAX_ENTLADEN'), 'wert' => -$geraete[1]['max_entladen'], 'art' => 'grau')) : array(),
        'baender' => $eins && $tot > 0 && $soll !== null ? array(array('von' => $soll - $tot, 'bis' => $soll + $tot, 'name' => zd_t('BILD.TOTBAND'), 'art' => 'plan')) : array());
    if ($karten) { $teile[] = array('art' => 'karten', 'id' => 'geraete', 'titel' => zd_t('BILD.T_GERAETE'), 'karten' => $karten); }

    $regler[] = array('id' => 'schutz_soc_min', 'name' => zd_t('BILD.R_SCHUTZ_MIN'), 'einstellung' => true, 'art' => 'ganz', 'min' => 0, 'max' => 100, 'einheit' => '%', 'wert' => (int) $c['schutz_soc_min']);
    $regler[] = array('id' => 'schutz_soc_max', 'name' => zd_t('BILD.R_SCHUTZ_MAX'), 'einstellung' => true, 'art' => 'ganz', 'min' => 0, 'max' => 100, 'einheit' => '%', 'wert' => (int) $c['schutz_soc_max']);
    $regler[] = array('id' => 'totband_w', 'name' => zd_t('BILD.TOTBAND'), 'einstellung' => true, 'art' => 'ganz', 'min' => 0, 'max' => max(500, $tot), 'schritt' => 5, 'einheit' => 'W', 'wert' => $tot, 'hilfe' => zd_t('BILD.H_TOTBAND'));
    return array('stand' => isset($lox['ts']) && (int) $lox['ts'] > 0 ? (int) $lox['ts'] : null, 'alt_ab' => max(60, zd_ok_grenze($c)),
        'hinweis' => $weg ? sprintf(zd_t('BILD.M_WEG'), implode(', ', $weg)) : '', 'teile' => $teile, 'regler' => $regler);
}

function zd_schaubild_speichern($block)
{
    $c = zd_config(false);
    $c['schaubild'] = $block;
    return zd_config_speichern($c) ? true : sprintf(zd_t('EINST.FEHLER_SPEICHERN'), zd_paths()['config']);
}

function zd_schaubild_einstellen($id, $wert)
{
    if (!in_array($id, array('schutz_soc_min', 'schutz_soc_max', 'totband_w'), true)) { return zd_t('EINST.SICH_UNBEKANNT'); }
    $c = zd_config(false);
    $c[$id] = (int) $wert;
    $g = zd_sicherung_wert_pruefen($id, $c[$id]);
    if ($g !== '') { return $g; }
    if ((int) $c['schutz_soc_min'] >= (int) $c['schutz_soc_max']) { return zd_t('EINST.FEHLER_SOC_REIHE'); }
    return zd_config_speichern($c) ? true : sprintf(zd_t('EINST.FEHLER_SPEICHERN'), zd_paths()['config']);
}

/** Die Befehle der Bruecke je Geraet ausgeschrieben, damit sperre() das Geraet kennt; Quelle ist die Oberflaeche. */
function zd_schaubild_befehle()
{
    $bin = zd_bin_dir();
    if ($bin === '') { return array(); }
    $z = require $bin . '/befehle_zuordnung.php';
    foreach (zd_geraete() as $nr => $g) {
        foreach (array('leistung' => 'watt', 'aus' => '', 'socmin' => 'prozent', 'socmax' => 'prozent') as $b => $feld) {
            $z['befehle'][($nr > 1 ? $nr . '/' : '') . $b] = array('tun' => function ($w, $t) use ($b, $feld, $nr) {
                return zd_befehl_quittung(zd_befehl_annehmen($b, (string) $nr, $feld === 'watt' ? (string) (int) $w : '', $feld === 'prozent' ? (string) (int) $w : '', false, 'schaubild', null, 'web'));
            }) + $z['befehle'][$b];
        }
    }
    return $z;
}

function zd_schaubild_sperre($befehl, $wert)
{
    $c = zd_config(false);
    if (empty($c['steuerung_ein'])) { return zd_t('DIENST.M_STEUERUNG_AUS'); }
    if (zd_dienst_pid() === 0) { return zd_t('BILD.G_DIENST'); }
    list($aktiv, $erlaubt) = zd_wache_sperre_urteil(zd_wache_einstellungen($c), 'schaubild', zd_wache_absender());
    if ($aktiv && !$erlaubt) { return zd_t('BILD.G_WACHE'); }
    if (substr($befehl, -8) !== 'leistung' || (int) $wert === 0) { return ''; }
    $nr = strpos($befehl, '/') === false ? 1 : (int) $befehl;
    $alle = zd_werte_jetzt($c);
    list($frei) = zd_schutz_pruefen((int) $wert > 0 ? 'laden' : 'entladen', isset($alle[$nr]) ? $alle[$nr] : array(), $c);
    return $frei ? '' : sprintf(zd_t('BILD.G_SCHUTZ'), $c['schutz_soc_min'], $c['schutz_soc_max'], $c['schutz_temp_min'], $c['schutz_temp_max']);
}

function zd_schaubild_linie()
{
    return array(
        't' => 'zd_t',
        'titel' => 'Zendure SolarFlow',
        'bild' => 'zd_schaubild',
        'cfg' => function () { return zd_config(false); },
        'speichern' => 'zd_schaubild_speichern',
        'einstellen' => 'zd_schaubild_einstellen',
        'befehle' => 'zd_schaubild_befehle',
        'sperre' => 'zd_schaubild_sperre',
    );
}

}
return zd_schaubild_linie();
