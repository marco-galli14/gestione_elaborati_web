<?php
ini_set('display_errors', '1');
ini_set('display_startup_errors', '1');
error_reporting(E_ALL);

session_start();
require_once __DIR__ . '/../helpers/ResponseHelper.php';

require_once __DIR__ . '/../controllers/AuthController.php';

require_once __DIR__ . '/../repositories/UserRepository.php';

try {
    require_once __DIR__ . '/../config/database.php';
    $method = $_SERVER['REQUEST_METHOD'];
    $path = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
    $base = rtrim(str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'])), '/');
    // Con mod_rewrite SCRIPT_NAME e' /blogtw/api/index.php.
    if (strpos($path, $base) !== 0) {
        ResponseHelper::error('Percorso non valido', 404);
        exit;
    }
    $resource = trim(substr($path, strlen($base)), '/');
    if ($resource === 'index.php') {
        $resource = '';
    }

    $extra = [
        'login' => 'POST',
        'logout' => 'POST',
        'sessione' => 'GET',
        /*
        'autori' => 'GET',
        'immagini' => 'POST',
        'articoli/casuali' => 'GET'
        */
    ];

    if (isset($extra[$resource])) {
        if ($method !== $extra[$resource]) {
            header('Allow: ' . $extra[$resource]);
            ResponseHelper::error('Metodo non consentito', 405);
            exit;
        }
        $auth = new AuthController(new UserRepository($db));
        switch ($resource) {
            case 'login':
                $auth->login();
                break;
            case 'logout':
                $auth->logout();
                break;
            case 'sessione':
                $auth->session();
                break;
            /*
            case 'autori':
                (new AuthorController(new AuthorRepository($db)))->index();
                break;
            case 'immagini':
                (new ImageController())->store();
                break;
            case 'articoli/casuali':
                (new ArticleController(new ArticleRepository($db)))->random();
                break;
            */
        }
        exit;
    }
    
    /**TODO */
    ResponseHelper::error('Endpoint non trovato', 404);
} catch (mysqli_sql_exception $e) {
    /*
    // Gli errori di vincolo sono tipicamente dovuti a ID autore/categoria inesistenti.
    if (in_array($e->getCode(), array(1452, 1062), true)) {
        ResponseHelper::error('Riferimento a un autore o a una categoria non valido', 400);
    } else {
        ResponseHelper::error('Errore del database: ' . $e->getMessage(), 500);
    } */
   ResponseHelper::error('Errore del database: ' . $e->getMessage(), 500);
} catch (Throwable $e) {
    ResponseHelper::error('Errore interno del server: ' . $e->getMessage(), 500);
}
