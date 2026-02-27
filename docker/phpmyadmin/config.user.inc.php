<?php
// PHPMyAdmin configuration for Cloud-1

// Security settings
$cfg['ShowPhpInfo'] = false;
$cfg['ShowServerInfo'] = false;
$cfg['ShowSQL'] = true;
$cfg['RetainQueryParams'] = true;

// Login settings
$cfg['LoginCookieRecall'] = false;
$cfg['LoginCookieDelete'] = true;
$cfg['LoginCookieStore'] = 0;
$cfg['LoginCookieValidity'] = 1440;

// Upload settings
$cfg['MaxUploadSize'] = 100 * 1024 * 1024; // 100MB

// Export settings
$cfg['Export']['method'] = 'quick';
$cfg['Export']['compression'] = 'gzip';

// General settings
$cfg['DropDatabaseLog'] = true;
$cfg['LogoutURL'] = '';
$cfg['AllowUserDropDatabase'] = false;

// Appearance
$cfg['ThemeDefault'] = 'pmahomme';

// Language
$cfg['DefaultLang'] = 'en';

// Servers configuration
$cfg['Servers'] = [];
$i = 1;

/* MySQL Server */
$cfg['Servers'][$i]['host'] = 'mysql';
$cfg['Servers'][$i]['port'] = '';
$cfg['Servers'][$i]['socket'] = '';
$cfg['Servers'][$i]['connect_type'] = 'tcp';
$cfg['Servers'][$i]['extension'] = 'mysqli';
$cfg['Servers'][$i]['compress'] = false;
$cfg['Servers'][$i]['AllowNoPassword'] = false;
$cfg['Servers'][$i]['user'] = 'root';
$cfg['Servers'][$i]['password'] = '';
$cfg['Servers'][$i]['bookmarktable'] = '';
$cfg['Servers'][$i]['relation'] = '';
$cfg['Servers'][$i]['table_info'] = '';
$cfg['Servers'][$i]['table_coords'] = '';
$cfg['Servers'][$i]['pdf_pages'] = '';
$cfg['Servers'][$i]['column_info'] = '';
$cfg['Servers'][$i]['history'] = '';
$cfg['Servers'][$i]['recent'] = '';
$cfg['Servers'][$i]['favorite'] = '';
$cfg['Servers'][$i]['users'] = '';
$cfg['Servers'][$i]['usergroups'] = '';
$cfg['Servers'][$i]['navigationhiding'] = '';
$cfg['Servers'][$i]['savedsearches'] = '';
$cfg['Servers'][$i]['central_columns'] = '';
