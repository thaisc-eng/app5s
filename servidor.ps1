# Servidor local simples para o App 5S (nao precisa instalar nada)
$porta = 8000
$pasta = (Get-Location).Path
if (-not (Test-Path (Join-Path $pasta "index.html"))) { $pasta = $PSScriptRoot }
Write-Host "Pasta do app: $pasta"
if (-not (Test-Path (Join-Path $pasta "index.html"))) {
  Write-Host ""
  Write-Host "ATENCAO: o arquivo index.html NAO esta nesta pasta."
  Write-Host "Coloque 'Abrir App 5S.bat' e 'servidor.ps1' na mesma pasta do index.html."
  Write-Host "Arquivos encontrados aqui:"; Get-ChildItem $pasta | ForEach-Object { Write-Host "  - $($_.Name)" }
  Read-Host "Enter para sair"; exit
}
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$porta/")
try { $listener.Start() } catch { Write-Host "A porta $porta ja esta em uso. Feche a outra janela preta do servidor e tente de novo."; Read-Host "Enter para sair"; exit }
Write-Host "App 5S rodando em http://localhost:$porta/"
Write-Host "NAO FECHE esta janela enquanto estiver usando o app."
Start-Process "http://localhost:$porta/"
$tipos = @{ ".html"="text/html; charset=utf-8"; ".js"="application/javascript; charset=utf-8"; ".css"="text/css; charset=utf-8"; ".json"="application/json"; ".png"="image/png"; ".jpg"="image/jpeg"; ".jpeg"="image/jpeg"; ".svg"="image/svg+xml"; ".ico"="image/x-icon" }
while ($listener.IsListening) {
  $ctx = $listener.GetContext()
  $resp = $ctx.Response
  try {
    $caminho = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath).TrimStart('/').Replace('/', '\')
    if ($caminho -eq "") { $caminho = "index.html" }
    $arquivo = Join-Path $pasta $caminho
    if (($caminho -notmatch '\.\.') -and (Test-Path -LiteralPath $arquivo -PathType Leaf)) {
      $bytes = [IO.File]::ReadAllBytes($arquivo)
      $ext = [IO.Path]::GetExtension($arquivo).ToLower()
      $resp.ContentType = if ($tipos[$ext]) { $tipos[$ext] } else { "application/octet-stream" }
      $resp.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
      Write-Host "Nao encontrado: $arquivo"
      $resp.StatusCode = 404
    }
  } catch { Write-Host "Erro: $_"; $resp.StatusCode = 500 }
  $resp.Close()
}
