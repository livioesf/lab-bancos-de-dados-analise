# Missao 05 (dashboard): sobe o Metabase, define a senha do usuario analista do PostgreSQL e faz a configuracao inicial pela API.
# Rodar na raiz do repositorio, com o Docker Desktop ativo e o banco olist carregado no PostgreSQL (a Missao 04 cria o papel analista).
$base = 'http://localhost:3000'
$chars = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'

function Nova-Senha {
  $s = -join ((1..16) | ForEach-Object { $chars[(Get-Random -Maximum $chars.Length)] })
  return ($s + 'Aa1')
}
function Env-Valor($nome) {
  $l = Get-Content .env | Where-Object { $_ -match ('^' + $nome + '=') } | Select-Object -First 1
  if ($l) { return ($l -replace ('^' + $nome + '='), '') }
  return ''
}
function Erro-Api($e) {
  if ($e.ErrorDetails -and $e.ErrorDetails.Message) { return $e.ErrorDetails.Message }
  return $e.Exception.Message
}

docker info 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) { 'O Docker Desktop nao esta com o motor ativo. Espere o indicador ficar verde e rode de novo.'; return }

'--- senhas no .env (os valores nao sao mostrados) ---'
foreach ($n in @('ANALISTA_PASSWORD', 'METABASE_ADMIN_PASSWORD')) {
  if (-not (Env-Valor $n)) { Add-Content -Encoding ascii .env ($n + '=' + (Nova-Senha)); ($n + ': criada') } else { ($n + ': ja existia') }
  $ex = @(Get-Content .env.example | Where-Object { $_ -match ('^' + $n + '=') })
  if ($ex.Count -eq 0) { Add-Content -Encoding ascii .env.example ($n + '=troque_esta_senha') }
}

'--- PostgreSQL: senha do usuario analista ---'
docker compose up -d postgres | Out-Null
for ($i = 0; $i -lt 30; $i++) { docker exec lab-postgres pg_isready -U lab_admin -d olist 2>$null | Out-Null; if ($LASTEXITCODE -eq 0) { break }; Start-Sleep -Seconds 3 }
$ana = Env-Valor 'ANALISTA_PASSWORD'
"ALTER ROLE analista PASSWORD :'senha';" | docker exec -i lab-postgres sh -c ('psql -U lab_admin -d olist -v ON_ERROR_STOP=1 -v senha=' + $ana)

'--- docker-compose.yml: servico do Metabase ---'
$arqC = Join-Path (Get-Location) 'docker-compose.yml'
$c = [System.IO.File]::ReadAllText($arqC)
$nl = "`n"
if ($c.Contains("`r`n")) { $nl = "`r`n" }
if ($c -notmatch 'lab-metabase') {
  $svc = @('  metabase:', '    image: metabase/metabase:v0.65.8', '    container_name: lab-metabase', '    profiles: ["metabase"]', '    depends_on:', '      - postgres', '    environment:', '      MB_DB_FILE: /metabase-data/metabase.db', '      JAVA_TIMEZONE: America/Recife', '      JAVA_OPTS: -Xmx1g', '    ports:', '      - "127.0.0.1:3000:3000"', '    volumes:', '      - metabasedata:/metabase-data', '') -join $nl
  $c = $c.Replace(($nl + 'volumes:' + $nl + '  pgdata:'), ($nl + $svc + $nl + 'volumes:' + $nl + '  pgdata:'))
  $c = [regex]::Replace($c, '(?m)^  oracledata:[^\r\n]*', ('  oracledata:' + $nl + '  metabasedata:'))
  [System.IO.File]::WriteAllText($arqC, $c, (New-Object System.Text.UTF8Encoding($false)))
  'servico metabase adicionado'
} else { 'servico metabase ja existia' }
docker compose config --quiet
if ($LASTEXITCODE -ne 0) { 'ERRO: o docker-compose.yml ficou invalido'; return }

'--- sobe o Metabase (a primeira vez baixa a imagem e leva alguns minutos) ---'
docker compose stop oracle sqlserver mysql 2>$null | Out-Null
docker compose up -d metabase
$pronto = $false
for ($i = 0; $i -lt 120; $i++) {
  try { $h = Invoke-RestMethod -Uri ($base + '/api/health') -TimeoutSec 5; if ($h.status -eq 'ok') { $pronto = $true; break } } catch { }
  Start-Sleep -Seconds 5
}
'Metabase pronto: ' + $pronto
if (-not $pronto) { 'ultimas linhas do log:'; docker logs lab-metabase --tail 30 2>&1; return }

$props = Invoke-RestMethod -Uri ($base + '/api/session/properties')
'versao do Metabase: ' + $props.version.tag
$adm = Env-Valor 'METABASE_ADMIN_PASSWORD'
$sess = $null
if (-not $props.'has-user-setup') {
  $corpo = @{ token = $props.'setup-token'; user = @{ first_name = 'Admin'; last_name = 'Olist'; email = 'admin@example.com'; password = $adm }; prefs = @{ site_name = 'Laboratorio Olist'; allow_tracking = $false }; database = @{ engine = 'postgres'; name = 'olist (PostgreSQL)'; details = @{ host = 'postgres'; port = 5432; dbname = 'olist'; user = 'analista'; password = $ana; ssl = $false } } } | ConvertTo-Json -Depth 8
  try { $r = Invoke-RestMethod -Method Post -Uri ($base + '/api/setup') -ContentType 'application/json' -Body $corpo; $sess = $r.id; 'configuracao inicial: feita' } catch { 'ERRO na configuracao inicial: ' + (Erro-Api $_) }
} else { 'configuracao inicial: ja existia' }
if (-not $sess) {
  try { $r = Invoke-RestMethod -Method Post -Uri ($base + '/api/session') -ContentType 'application/json' -Body (@{ username = 'admin@example.com'; password = $adm } | ConvertTo-Json); $sess = $r.id } catch { 'ERRO no login: ' + (Erro-Api $_) }
}
if ($sess) {
  $dbs = Invoke-RestMethod -Headers @{ 'X-Metabase-Session' = $sess } -Uri ($base + '/api/database')
  $lista = $dbs.data
  if (-not $lista) { $lista = $dbs }
  '--- bancos conectados ao Metabase ---'
  $lista | ForEach-Object { 'id=' + $_.id + '; nome=' + $_.name + '; motor=' + $_.engine }
}
'--- fim ---'
