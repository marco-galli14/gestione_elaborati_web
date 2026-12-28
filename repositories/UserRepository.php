<?php
class UserRepository {
    private $db;

    public function __construct($db) {
        $this->db = $db;
    }

    public function authenticate($username, $password) {
        $stmt = $this->db->prepare();
        /**TODO 
         * deve ritornare id, email, password e ruolo
        */
    }

}