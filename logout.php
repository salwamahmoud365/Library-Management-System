<?php
/**
 * Logout Page
 */

require_once 'config/config.php';

session_destroy();
header('Location: ' . url('index.php'));
exit();

