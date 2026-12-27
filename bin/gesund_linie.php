<?php
/* Angaben fuer den Healthcheck (bin/healthcheck, gesund.php). */
return array(
    'name' => 'Zendure SolarFlow',
    'bibliothek' => 'html/zd_lib.php',
    'lage' => 'zd_gesund_lage',
    'takt' => array('cron.01min'),
    'konfig' => array('zendure.json' => '.backup.json'),
);
