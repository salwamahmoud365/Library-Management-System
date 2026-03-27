<?php
/**
 * Test CSS Path - Debug tool
 * Access: http://localhost/database/test_css.php
 */

require_once 'config/config.php';
?>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>CSS Path Debug</title>
    <link rel="stylesheet" href="<?php echo asset('css/style.css'); ?>">
    <style>
        .debug-info {
            background: #f5f5f5;
            padding: 20px;
            margin: 20px;
            border-radius: 5px;
            font-family: monospace;
        }
        .success { color: green; }
        .error { color: red; }
    </style>
</head>
<body>
    <div class="content-wrapper">
        <h1>CSS Path Debug Tool</h1>
        
        <div class="debug-info">
            <h2>Path Information</h2>
            <p><strong>Current File:</strong> <?php echo $_SERVER['PHP_SELF']; ?></p>
            <p><strong>Script Directory:</strong> <?php echo dirname($_SERVER['PHP_SELF']); ?></p>
            <p><strong>CSS Path Generated:</strong> <?php echo asset('css/style.css'); ?></p>
            <p><strong>JS Path Generated:</strong> <?php echo asset('js/main.js'); ?></p>
        </div>

        <?php
        // Test if CSS file exists
        $css_path = asset('css/style.css');
        // Convert relative path to absolute
        $css_relative = str_replace('../', '', $css_path);
        $css_full = __DIR__ . '/' . $css_relative;
        $css_exists = file_exists($css_full);
        ?>
        
        <div class="debug-info">
            <h2>File Check</h2>
            <p><strong>CSS File Path (relative):</strong> <?php echo $css_relative; ?></p>
            <p><strong>CSS File Path (absolute):</strong> <?php echo $css_full; ?></p>
            <p><strong>CSS File Exists:</strong> 
                <span class="<?php echo $css_exists ? 'success' : 'error'; ?>">
                    <?php echo $css_exists ? 'YES ✓' : 'NO ✗'; ?>
                </span>
            </p>
        </div>

        <div class="debug-info">
            <h2>CSS Test</h2>
            <p>If the button below is styled (blue background, white text), CSS is working:</p>
            <button class="btn btn-primary">Test Button</button>
            <p>If the button looks plain/unstyled, CSS is not loading correctly.</p>
        </div>

        <div class="debug-info">
            <h2>Quick Fix</h2>
            <p>If CSS is not working, try these:</p>
            <ol>
                <li>Check browser console (F12) for 404 errors on CSS file</li>
                <li>Verify the CSS path in the page source matches the actual file location</li>
                <li>Check file permissions on assets/css/style.css</li>
                <li>Try accessing CSS directly: <a href="<?php echo asset('css/style.css'); ?>" target="_blank"><?php echo asset('css/style.css'); ?></a></li>
            </ol>
        </div>
    </div>
</body>
</html>

