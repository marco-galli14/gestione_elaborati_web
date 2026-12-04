<?php
mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
$db = new mysqli('localhost', 'root', 'root', 'gestione_elaborati_web');
$db->set_charset('utf8mb4');