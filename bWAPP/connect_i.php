<?php

/*

bWAPP, or a buggy web application, is a free and open source deliberately insecure web application.
It helps security enthusiasts, developers and students to discover and to prevent web vulnerabilities.
bWAPP covers all major known web vulnerabilities, including all risks from the OWASP Top 10 project!
It is for security-testing and educational purposes only.

Enjoy!

Malik Mesellem
Twitter: @MME_IT

bWAPP is licensed under a Creative Commons Attribution-NonCommercial-NoDerivatives 4.0 International License (http://creativecommons.org/licenses/by-nc-nd/4.0/). Copyright © 2014 MME BVBA. All rights reserved.

*/

// Connection settings
include("config.inc.php");

// Connects to the server
$link = @new mysqli($server, $username, $password, $database);

// Checks the connection
if($link->connect_error)
{
    if (strpos($link->connect_error, "Unknown database") !== false) {
        header("Location: install.php?install=yes");
        exit;
    }
    // @mail($recipient, "Connection failed: ", $link->connect_error);
    
    die("Connection failed: " . $link->connect_error);   
   
}
else
{
    // Checks if the 'users' table exists
    $check = $link->query("SHOW TABLES LIKE 'users'");
    if($check->num_rows == 0)
    {
        header("Location: install.php?install=yes");
        exit;
    }
}

// $link->close();

?>