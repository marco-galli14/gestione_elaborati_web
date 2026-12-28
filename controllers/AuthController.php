<?php
class AuthController {
    private $repository;

    public function __construct($repository) {
        $this->repository = $repository;
    }

    public function login() {
        $data = json_decode(file_get_contents("php://input"), true);
        if (!is_string($data["username"] ?? NULL) || !is_string($data["password"] ?? NULL)) {
            ResponseHelper::error('Credenziali non valide', 400);
            return;
        }
        $user = $this->repository->authenticate($data["username"],$data["password"]);
        if (!$user) {
            ResponseHelper::error('Credenziali non valide', 401);
            return;
        }
        session_regenerate_id(true);
        $_SESSION["utente"] = $user;
        ResponseHelper::json($user);
        return;
    }

    public function session() {
        ResponseHelper::json($_SESSION['utente'] ?? null);
    }

    public function logout() {
        $_SESSION = [];
        session_destroy();
        http_response_code(204);
    }
}
