# Missao 05 (dashboard): conecta o Metabase ao banco olist (usuario analista), cria os cartoes a partir das consultas SQL de
# missao-05-dashboard\consultas, monta o dashboard e confere os numeros. Usa curl.exe com tempo limite em todas as chamadas.
# Rodar com o Metabase no ar (01_subir_metabase.ps1). A saida e gravada em missao-05-dashboard\evidencias\criar_dashboard.txt.
Set-Location (Split-Path -Parent $PSScriptRoot)
$log = New-Object System.Collections.ArrayList
function Say($m) { [void]$log.Add([string]$m); Write-Host $m }
function Fim {
  New-Item -ItemType Directory -Force 'missao-05-dashboard\evidencias' | Out-Null
  ($log -join "`r`n") | Out-File -Encoding utf8 'missao-05-dashboard\evidencias\criar_dashboard.txt'
  ($log -join "`n") | clip
  Write-Host '--- resultado copiado ---'
}

docker info 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) {
  Say 'Docker parado: abrindo o Docker Desktop e esperando o motor (ate 5 minutos)'
  $exe = 'C:\Program Files\Docker\Docker\Docker Desktop.exe'
  if (Test-Path $exe) { Start-Process $exe }
  for ($i = 0; $i -lt 60; $i++) { docker info 2>$null | Out-Null; if ($LASTEXITCODE -eq 0) { break }; Start-Sleep -Seconds 5 }
}
docker info 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) { Say 'O Docker nao ficou pronto em 5 minutos. Abra o Docker Desktop, espere o motor ficar ativo e rode de novo.'; Fim; return }

docker compose up -d postgres metabase 2>&1 | Out-Null
$base = 'http://localhost:3000'
$pronto = $false
for ($i = 0; $i -lt 60; $i++) {
  $h = curl.exe -s --max-time 5 ($base + '/api/health')
  if ("$h" -match '"ok"') { $pronto = $true; break }
  Start-Sleep -Seconds 5
}
Say ('Metabase pronto: ' + $pronto)
if (-not $pronto) { Say 'ultimas linhas do log do Metabase:'; docker logs lab-metabase --tail 15 2>&1 | ForEach-Object { Say $_ }; Fim; return }

$tmp = Join-Path (Get-Location).Path 'tmp_api.json'
function Chamar($metodo, $caminho, $obj, $seg) {
  $a = @('-s', '--max-time', [string]$seg, '-X', $metodo, '-w', '\nHTTP %{http_code}')
  if ($sess) { $a += @('-H', ('X-Metabase-Session: ' + $sess)) }
  if ($null -ne $obj) {
    [System.IO.File]::WriteAllText($tmp, ($obj | ConvertTo-Json -Depth 12 -Compress), (New-Object System.Text.UTF8Encoding($false)))
    $a += @('-H', 'Content-Type: application/json', '--data-binary', ('@' + $tmp))
  }
  $a += ($base + $caminho)
  $t0 = Get-Date
  $saida = & curl.exe @a 2>&1
  $cod = $LASTEXITCODE
  Remove-Item $tmp -ErrorAction SilentlyContinue
  $txt = ($saida | Out-String)
  $i = $txt.LastIndexOf('HTTP ')
  $http = ''
  $corpo = $txt
  if ($i -ge 0) { $http = $txt.Substring($i + 5).Trim(); $corpo = $txt.Substring(0, $i) }
  $dados = $null
  try { if ($corpo.Trim().Length -gt 0) { $dados = $corpo | ConvertFrom-Json } } catch { }
  return [pscustomobject]@{ Http = $http; Curl = $cod; Corpo = $corpo; Dados = $dados; Seg = [Math]::Round(((Get-Date) - $t0).TotalSeconds, 1) }
}
function Foto-Postgres {
  Say '  [o que o PostgreSQL esta fazendo agora]'
  $q = 'select pid, state, wait_event_type, wait_event, left(query, 90) from pg_stat_activity where datname = ''olist'''
  $q | docker exec -i lab-postgres psql -U lab_admin -d olist -At 2>&1 | ForEach-Object { Say ('  ' + $_) }
}
function Env-Valor($nome) {
  $l = Get-Content .env | Where-Object { $_ -match ('^' + $nome + '=') } | Select-Object -First 1
  if ($l) { return ($l -replace ('^' + $nome + '='), '') }
  return ''
}

$sess = $null
$r = Chamar 'POST' '/api/session' @{ username = 'admin@example.com'; password = (Env-Valor 'METABASE_ADMIN_PASSWORD') } 30
if ($r.Dados) { $sess = $r.Dados.id }
Say ('login: ' + [bool]$sess)
if (-not $sess) { Say ('HTTP ' + $r.Http + '; curl ' + $r.Curl); Fim; return }

Say '--- banco de dados ---'
$r = Chamar 'GET' '/api/database' $null 30
$lista = $r.Dados.data
if (-not $lista) { $lista = $r.Dados }
$db = @($lista | Where-Object { $_.name -eq 'olist (PostgreSQL)' }) | Select-Object -First 1
if (-not $db) {
  $r = Chamar 'POST' '/api/database' @{ engine = 'postgres'; name = 'olist (PostgreSQL)'; details = @{ host = 'postgres'; port = 5432; dbname = 'olist'; user = 'analista'; password = (Env-Valor 'ANALISTA_PASSWORD'); ssl = $false }; is_full_sync = $true; auto_run_queries = $true } 120
  $db = $r.Dados
}
$dbId = $db.id
Say ('banco olist: id=' + $dbId)
if (-not $dbId) { Say ('HTTP ' + $r.Http + '; curl ' + $r.Curl); Fim; return }
foreach ($d in @($lista | Where-Object { $_.name -eq 'Sample Database' })) { $x = Chamar 'DELETE' ('/api/database/' + $d.id) $null 60; Say ('Sample Database removido: HTTP ' + $x.Http) }
$sync = ''
for ($i = 0; $i -lt 40; $i++) {
  $x = Chamar 'GET' ('/api/database/' + $dbId) $null 30
  if ($x.Dados) { $sync = $x.Dados.initial_sync_status }
  if ($sync -eq 'complete') { break }
  Start-Sleep -Seconds 3
}
Say ('sincronizacao do banco: ' + $sync)

$tituloDash = 'Laboratório Olist: visão geral das vendas'
$cartoes = @(
  @{ arq = 'kpi_receita_total';     nome = 'Receita total (pedidos entregues)';          tipo = 'scalar'; row = 0;  col = 0;  w = 6;  h = 3 },
  @{ arq = 'kpi_pedidos_entregues'; nome = 'Pedidos entregues';                          tipo = 'scalar'; row = 0;  col = 6;  w = 6;  h = 3 },
  @{ arq = 'kpi_ticket_medio';      nome = 'Ticket médio por pedido';                    tipo = 'scalar'; row = 0;  col = 12; w = 6;  h = 3 },
  @{ arq = 'kpi_pct_atrasos';       nome = 'Entregas atrasadas (%)';                     tipo = 'scalar'; row = 0;  col = 18; w = 6;  h = 3 },
  @{ arq = 'receita_mensal';        nome = 'Receita por mês';                            tipo = 'line';   row = 3;  col = 0;  w = 12; h = 6 },
  @{ arq = 'pedidos_mensal';        nome = 'Pedidos entregues por mês';                  tipo = 'bar';    row = 3;  col = 12; w = 12; h = 6 },
  @{ arq = 'receita_por_estado';    nome = 'Receita por estado (10 maiores)';            tipo = 'bar';    row = 9;  col = 0;  w = 12; h = 6 },
  @{ arq = 'top_categorias';        nome = 'Categorias com maior receita (10 maiores)';  tipo = 'row';    row = 9;  col = 12; w = 12; h = 6 },
  @{ arq = 'pedidos_por_status';    nome = 'Pedidos por status';                         tipo = 'row';    row = 15; col = 0;  w = 12; h = 6 }
)

Say '--- limpando versoes anteriores ---'
$r = Chamar 'GET' '/api/dashboard' $null 60
foreach ($d in @($r.Dados)) { if ($d.name -eq $tituloDash) { Chamar 'PUT' ('/api/dashboard/' + $d.id) @{ archived = $true } 60 | Out-Null } }
$r = Chamar 'GET' '/api/card' $null 60
$nomes = @($cartoes | ForEach-Object { $_.nome })
foreach ($k in @($r.Dados)) { if ($nomes -contains $k.name) { Chamar 'PUT' ('/api/card/' + $k.id) @{ archived = $true } 60 | Out-Null } }

Say '--- cartoes ---'
foreach ($c in $cartoes) {
  $bruto = Get-Content ('missao-05-dashboard\consultas\' + $c.arq + '.sql') -Raw
  $partes = @($bruto -split "`r?`n")
  $desc = ((($partes | Where-Object { $_ -match '^\s*--' }) -join ' ') -replace '--\s*', '').Trim()
  $sql = (($partes | Where-Object { $_ -notmatch '^\s*--' }) -join "`n").Trim().TrimEnd(';')
  Say ('criando cartao: ' + $c.nome)
  $r = Chamar 'POST' '/api/card' @{ name = $c.nome; description = $desc; display = $c.tipo; visualization_settings = @{}; dataset_query = @{ database = $dbId; type = 'native'; native = @{ query = $sql } } } 90
  if ($r.Dados -and $r.Dados.id) {
    $c.id = $r.Dados.id
    Say ('  ok em ' + $r.Seg + ' s (id=' + $c.id + ')')
  } else {
    $resto = ($r.Corpo + '')
    Say ('  FALHOU: HTTP ' + $r.Http + '; curl ' + $r.Curl + '; ' + $r.Seg + ' s; ' + $resto.Substring(0, [Math]::Min(300, $resto.Length)))
    Foto-Postgres
  }
}

Say '--- dashboard ---'
$ok = @($cartoes | Where-Object { $_.id })
Say ('cartoes criados: ' + $ok.Count + ' de ' + $cartoes.Count)
if ($ok.Count -gt 0) {
  $dash = Chamar 'POST' '/api/dashboard' @{ name = $tituloDash; description = 'Receita, pedidos, entregas e categorias a partir das views da Missão 02 (base pública da Olist, licença CC BY-NC-SA 4.0).' } 60
  $dashId = $dash.Dados.id
  $linhas = @()
  $n = -1
  foreach ($c in $ok) { $linhas += @{ id = $n; card_id = $c.id; row = $c.row; col = $c.col; size_x = $c.w; size_y = $c.h; visualization_settings = @{}; parameter_mappings = @() }; $n-- }
  $r = Chamar 'PUT' ('/api/dashboard/' + $dashId) @{ dashcards = $linhas } 90
  Say ('montagem do dashboard: HTTP ' + $r.Http + ' em ' + $r.Seg + ' s')
  Say ('ENDERECO DO DASHBOARD: ' + $base + '/dashboard/' + $dashId)
}

Say '--- validacao dos numeros ---'
$esperado = @{ kpi_receita_total = '15422461.77'; kpi_pedidos_entregues = '96477'; kpi_ticket_medio = '159.86'; kpi_pct_atrasos = '8.11' }
$fixas = @{ receita_por_estado = 10; top_categorias = 10; pedidos_por_status = 8 }
$inv = [System.Globalization.CultureInfo]::InvariantCulture
foreach ($c in $ok) {
  $r = Chamar 'POST' ('/api/card/' + $c.id + '/query') @{} 90
  $rows = @($r.Dados.data.rows)
  if (-not $r.Dados) { Say ($c.nome + ': sem resposta (HTTP ' + $r.Http + ')'); continue }
  if ($esperado.ContainsKey($c.arq)) {
    $v = [double]$rows[0][0]
    $e = [double]::Parse($esperado[$c.arq], $inv)
    $res = 'DIFERENTE'
    if ([Math]::Abs($v - $e) -lt 0.005) { $res = 'OK' }
    Say ($c.nome + ': ' + $v.ToString($inv) + ' (esperado ' + $esperado[$c.arq] + '): ' + $res)
  } elseif ($fixas.ContainsKey($c.arq)) {
    $res = 'DIFERENTE'
    if ($rows.Count -eq $fixas[$c.arq]) { $res = 'OK' }
    Say ($c.nome + ': ' + $rows.Count + ' linhas (esperado ' + $fixas[$c.arq] + '): ' + $res)
  } else {
    Say ($c.nome + ': ' + $rows.Count + ' linhas')
  }
}
Say '--- fim ---'
Fim
