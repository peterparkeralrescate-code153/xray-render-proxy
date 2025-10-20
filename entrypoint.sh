#!/bin/bash
set -e

echo "=========================================="
echo "   Iniciando Xray Proxy en Render"
echo "=========================================="

# Generar UUID si no existe o usar el proporcionado por variable de entorno
if [ -z "$UUID" ]; then
    UUID=$(uuidgen)
    echo "⚠️  UUID generado automáticamente: $UUID"
else
    echo "✓ Usando UUID proporcionado"
fi

# Obtener el nombre de la app de Render (o usar variable de entorno)
if [ -z "$RENDER_EXTERNAL_HOSTNAME" ]; then
    HOSTNAME="${APP_NAME:-proxy}.onrender.com"
else
    HOSTNAME="$RENDER_EXTERNAL_HOSTNAME"
fi

echo "📍 Hostname: $HOSTNAME"
echo "🔑 UUID: $UUID"

# Reemplazar el UUID en la configuración de Xray
sed -i "s/PLACEHOLDER_UUID/$UUID/g" /etc/xray/config.json

# Generar el enlace de conexión VLESS
VLESS_LINK="vless://${UUID}@${HOSTNAME}:443?encryption=none&security=tls&type=ws&host=${HOSTNAME}&path=%2Fvless-ws#Xray-Render"

echo ""
echo "=========================================="
echo "   INFORMACIÓN DE CONEXIÓN"
echo "=========================================="
echo ""
echo "📱 Enlace VLESS (copia este enlace completo):"
echo "$VLESS_LINK"
echo ""
echo "📋 Configuración manual:"
echo "  • Servidor: $HOSTNAME"
echo "  • Puerto: 443"
echo "  • UUID: $UUID"
echo "  • Encriptación: none"
echo "  • Tipo: WebSocket"
echo "  • Path: /vless-ws"
echo "  • TLS: Activado (usa el TLS de Render)"
echo "  • SNI: $HOSTNAME"
echo ""

# Generar código QR para el enlace
echo "🔲 Generando código QR..."
qrencode -t UTF8 "$VLESS_LINK" > /tmp/qr.txt

# Crear página HTML con el código QR
cat > /wwwroot/qr.html <<EOF
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Xray Proxy - Configuración</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }
        .container {
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            padding: 40px;
            max-width: 600px;
            width: 100%;
        }
        h1 {
            color: #667eea;
            margin-bottom: 10px;
            font-size: 28px;
        }
        .status {
            background: #10b981;
            color: white;
            padding: 10px 20px;
            border-radius: 25px;
            display: inline-block;
            margin-bottom: 30px;
            font-weight: 600;
        }
        .section {
            margin: 25px 0;
            padding: 20px;
            background: #f8fafc;
            border-radius: 10px;
            border-left: 4px solid #667eea;
        }
        .section h2 {
            color: #334155;
            font-size: 18px;
            margin-bottom: 15px;
        }
        .qr-container {
            background: white;
            padding: 20px;
            border-radius: 10px;
            text-align: center;
            margin: 20px 0;
        }
        .qr-code {
            font-family: monospace;
            white-space: pre;
            line-height: 1;
            font-size: 8px;
            display: inline-block;
            background: white;
            padding: 10px;
        }
        .link-box {
            background: #1e293b;
            color: #10b981;
            padding: 15px;
            border-radius: 8px;
            font-family: monospace;
            word-break: break-all;
            font-size: 12px;
            margin: 10px 0;
        }
        .config-item {
            display: flex;
            justify-content: space-between;
            padding: 10px 0;
            border-bottom: 1px solid #e2e8f0;
        }
        .config-item:last-child {
            border-bottom: none;
        }
        .config-label {
            font-weight: 600;
            color: #64748b;
        }
        .config-value {
            color: #1e293b;
            font-family: monospace;
            font-size: 14px;
        }
        .copy-btn {
            background: #667eea;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
            margin-top: 10px;
            transition: background 0.3s;
        }
        .copy-btn:hover {
            background: #5568d3;
        }
        .instructions {
            background: #fef3c7;
            border-left: 4px solid #f59e0b;
            padding: 15px;
            border-radius: 8px;
            margin-top: 20px;
        }
        .instructions h3 {
            color: #92400e;
            margin-bottom: 10px;
        }
        .instructions ol {
            margin-left: 20px;
            color: #78350f;
        }
        .instructions li {
            margin: 5px 0;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🚀 Xray Proxy</h1>
        <span class="status">✓ Activo</span>

        <div class="section">
            <h2>📱 Escanear código QR</h2>
            <div class="qr-container">
                <pre class="qr-code">$(cat /tmp/qr.txt)</pre>
            </div>
            <p style="color: #64748b; font-size: 14px; text-align: center;">
                Escanea con tu app cliente (v2rayNG, v2rayN, ShadowRocket)
            </p>
        </div>

        <div class="section">
            <h2>🔗 Enlace de conexión</h2>
            <div class="link-box" id="vlessLink">$VLESS_LINK</div>
            <button class="copy-btn" onclick="copyLink()">📋 Copiar enlace</button>
        </div>

        <div class="section">
            <h2>⚙️ Configuración manual</h2>
            <div class="config-item">
                <span class="config-label">Servidor:</span>
                <span class="config-value">$HOSTNAME</span>
            </div>
            <div class="config-item">
                <span class="config-label">Puerto:</span>
                <span class="config-value">443</span>
            </div>
            <div class="config-item">
                <span class="config-label">UUID:</span>
                <span class="config-value">$UUID</span>
            </div>
            <div class="config-item">
                <span class="config-label">Encriptación:</span>
                <span class="config-value">none</span>
            </div>
            <div class="config-item">
                <span class="config-label">Transporte:</span>
                <span class="config-value">WebSocket</span>
            </div>
            <div class="config-item">
                <span class="config-label">Path:</span>
                <span class="config-value">/vless-ws</span>
            </div>
            <div class="config-item">
                <span class="config-label">TLS:</span>
                <span class="config-value">Activado</span>
            </div>
        </div>

        <div class="instructions">
            <h3>📖 Instrucciones</h3>
            <ol>
                <li>Descarga la app cliente para tu dispositivo</li>
                <li>Escanea el código QR o copia el enlace VLESS</li>
                <li>Activa el proxy y disfruta</li>
            </ol>
        </div>
    </div>

    <script>
        function copyLink() {
            const link = document.getElementById('vlessLink').textContent;
            navigator.clipboard.writeText(link).then(() => {
                const btn = event.target;
                const originalText = btn.textContent;
                btn.textContent = '✓ Copiado!';
                btn.style.background = '#10b981';
                setTimeout(() => {
                    btn.textContent = originalText;
                    btn.style.background = '#667eea';
                }, 2000);
            });
        }
    </script>
</body>
</html>
EOF

# Crear página principal simple (camuflaje)
cat > /wwwroot/index.html <<EOF
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Personal Blog</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
            line-height: 1.6;
            color: #333;
            background: #f5f5f5;
        }
        header {
            background: white;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            padding: 20px 0;
        }
        .container {
            max-width: 800px;
            margin: 0 auto;
            padding: 0 20px;
        }
        h1 { color: #2c3e50; margin-bottom: 10px; }
        .tagline { color: #7f8c8d; }
        main { padding: 40px 0; }
        .post {
            background: white;
            padding: 30px;
            margin-bottom: 20px;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        .post h2 { color: #2c3e50; margin-bottom: 10px; }
        .post-meta { color: #7f8c8d; font-size: 14px; margin-bottom: 15px; }
        footer {
            background: #34495e;
            color: white;
            text-align: center;
            padding: 20px 0;
            margin-top: 40px;
        }
    </style>
</head>
<body>
    <header>
        <div class="container">
            <h1>My Personal Blog</h1>
            <p class="tagline">Thoughts, stories and ideas</p>
        </div>
    </header>
    
    <main class="container">
        <article class="post">
            <h2>Welcome to My Blog</h2>
            <p class="post-meta">Posted on October 20, 2025</p>
            <p>This is a simple personal blog where I share my thoughts and experiences. Stay tuned for more content!</p>
        </article>
        
        <article class="post">
            <h2>About This Site</h2>
            <p class="post-meta">Posted on October 15, 2025</p>
            <p>This website is built with simplicity in mind. It focuses on content and readability.</p>
        </article>
    </main>
    
    <footer>
        <div class="container">
            <p>&copy; 2025 Personal Blog. All rights reserved.</p>
        </div>
    </footer>
</body>
</html>
EOF

echo ""
echo "=========================================="
echo "   Iniciando servicios..."
echo "=========================================="

# Iniciar Nginx
echo "🌐 Iniciando Nginx..."
nginx -t && nginx

# Verificar que Nginx está corriendo
if pgrep nginx > /dev/null; then
    echo "✓ Nginx iniciado correctamente"
else
    echo "✗ Error al iniciar Nginx"
    exit 1
fi

# Iniciar Xray
echo "🚀 Iniciando Xray-core..."
/usr/local/bin/xray -config /etc/xray/config.json &
XRAY_PID=$!

# Esperar un momento para que Xray inicie
sleep 2

# Verificar que Xray está corriendo
if ps -p $XRAY_PID > /dev/null; then
    echo "✓ Xray iniciado correctamente (PID: $XRAY_PID)"
else
    echo "✗ Error al iniciar Xray"
    exit 1
fi

echo ""
echo "=========================================="
echo "   ✅ Sistema iniciado correctamente"
echo "=========================================="
echo ""
echo "🌍 Accede a: https://$HOSTNAME/qr"
echo "📱 Para ver tu código QR y enlace de conexión"
echo ""
echo "⏳ Manteniendo servicios activos..."
echo ""

# Mantener el contenedor vivo y monitorear procesos
while true; do
    # Verificar que Xray sigue corriendo
    if ! ps -p $XRAY_PID > /dev/null; then
        echo "⚠️  Xray se ha detenido, reiniciando..."
        /usr/local/bin/xray -config /etc/xray/config.json &
        XRAY_PID=$!
    fi
    
    # Verificar que Nginx sigue corriendo
    if ! pgrep nginx > /dev/null; then
        echo "⚠️  Nginx se ha detenido, reiniciando..."
        nginx
    fi
    
    sleep 30
done