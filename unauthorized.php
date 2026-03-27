<?php
/**
 * Unauthorized Access Page
 */

require_once 'config/config.php';
$page_title = 'Unauthorized Access';
require_once 'includes/header.php';
?>

<div class="error-page">
    <div class="error-content">
        <i class="fas fa-lock"></i>
        <h1>403 - Unauthorized Access</h1>
        <p>You don't have permission to access this page.</p>
        <a href="<?php echo url('dashboard.php'); ?>" class="btn btn-primary">Go to Dashboard</a>
    </div>
</div>

<?php require_once 'includes/footer.php'; ?>

