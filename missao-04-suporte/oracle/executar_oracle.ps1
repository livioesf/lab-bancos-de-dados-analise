# Missao 04 (Oracle 26ai Free): acesso e permissoes, backup frio do volume Docker, incidente (DROP USER olist CASCADE) e restauracao.
# Rodar na raiz do repositorio, com o Docker Desktop ativo e o schema olist ja carregado (Missao 03).
# O Data Pump nao serve nesta imagem: a exportacao em modo SCHEMA falha (ORA-00600 unable to load XDB library)
# e a importacao falha em todos os modos (ORA-65047, SYS.ALL_XML_TABLES invalido).
# O backup frio para o container, compacta o volume de dados e o religa; o schema so e apagado se o backup estiver valido.
# O usuario analista recebe uma senha aleatoria que nao e mostrada nem gravada.
$pasta = 'missao-04-suporte\oracle'
$vol = 'lab-bancos-de-dados-analise_oracledata'
$img = 'container-registry.oracle.com/database/free:latest-lite'
$bkdir = Join-Path (Get-Location) 'backups'
$tgz = 'oracle_volume_' + (Get-Date -Format 'yyyyMMdd_HHmmss') + '.tgz'
$chars = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'
$ana = (-join ((1..16) | ForEach-Object { $chars[(Get-Random -Maximum $chars.Length)] })) + 'Aa1'

function Ora($arq) {
  (Get-Content (Join-Path $pasta $arq) -Raw) -replace "`r", '' | docker exec -i -e ('ANALISTA_PWD=' + $ana) lab-oracle sh -c 'sed -e s/__PWD__/$ORACLE_PWD/g -e s/__APWD__/$ANALISTA_PWD/g | sqlplus -s /nolog'
}
function Verificar {
  ((Get-Content 'missao-03-dialetos\oracle\04_verificar.sql' -Raw) -replace "`r", '') | docker exec -i lab-oracle sh -c 'sed s/__PWD__/$ORACLE_PWD/ | sqlplus -s /nolog' | Out-String
}
function Esperar-Oracle {
  $conn = "WHENEVER SQLERROR EXIT FAILURE`nCONNECT sys/`"__PWD__`"@//localhost:1521/FREEPDB1 AS SYSDBA`nEXIT`n"
  for ($i = 0; $i -lt 90; $i++) {
    $t = ($conn | docker exec -i lab-oracle sh -c 'sed s/__PWD__/$ORACLE_PWD/ | sqlplus -s /nolog' 2>&1 | Out-String)
    if ($t -notmatch 'ORA-125|ORA-01033|ORA-01034|ORA-01109|Error response|is not running') { break }
    Start-Sleep -Seconds 5
  }
}

docker info 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) { 'O Docker Desktop nao esta com o motor ativo. Espere o indicador ficar verde e rode de novo.'; return }
Esperar-Oracle

'--- limpeza de jobs antigos do Data Pump ---'
Ora '00b_limpar_datapump.sql'
'--- 01 acesso: papel olist_leitura e usuario analista ---'
Ora '01_acesso.sql'
'--- 02 testes executados como analista ---'
Ora '02_teste_analista.sql'
'--- baseline antes do backup ---'
Ora '03_baseline.sql'
$antes = Verificar

'--- backup frio do volume Docker ---'
$sw = [System.Diagnostics.Stopwatch]::StartNew()
docker stop -t 180 lab-oracle | Out-Null
$stopOk = ($LASTEXITCODE -eq 0)
'parada limpa do container: ' + $stopOk
docker run --rm -u root --entrypoint tar -v ($vol + ':/data:ro') -v ($bkdir + ':/backup') $img czf ('/backup/' + $tgz) -C /data .
$tarOk = ($LASTEXITCODE -eq 0)
$sw.Stop()
'tempo da parada e da compactacao (s): ' + [Math]::Round($sw.Elapsed.TotalSeconds, 2)
$tam = 0
if (Test-Path ($bkdir + '\' + $tgz)) { $tam = (Get-Item ($bkdir + '\' + $tgz)).Length }
'arquivo: backups\' + $tgz + ' (' + $tam + ' bytes)'
$itens = (docker run --rm -u root --entrypoint sh -v ($bkdir + ':/backup') $img -c ('tar tzf /backup/' + $tgz + ' | wc -l') 2>&1 | Out-String).Trim()
'itens dentro do arquivo: ' + $itens
$itensNum = 0
if ($itens -match '^\d+$') { $itensNum = [int]$itens }
$backupOk = $stopOk -and $tarOk -and ($tam -gt 100000000) -and ($itensNum -gt 10)
'backup valido (parada limpa, tar sem erro, mais de 100 MB e mais de 10 itens): ' + $backupOk
'--- religa o Oracle ---'
docker compose up -d oracle | Out-Null
Esperar-Oracle
if (-not $backupOk) { 'BACKUP INVALIDO: nada foi apagado.'; return }
$apos = Verificar
'o banco voltou identico depois de parar e religar: ' + ($antes -eq $apos)

'--- incidente: DROP USER olist CASCADE ---'
Ora '05_incidente.sql'

'--- restauracao: devolve o volume a partir do backup guardado no computador ---'
$sw = [System.Diagnostics.Stopwatch]::StartNew()
docker stop -t 180 lab-oracle | Out-Null
docker run --rm -u root --entrypoint sh -v ($vol + ':/data') -v ($bkdir + ':/backup') $img -c ('rm -rf /data/* /data/.[!.]* ; tar xzf /backup/' + $tgz + ' -C /data')
$restOk = ($LASTEXITCODE -eq 0)
docker compose up -d oracle | Out-Null
Esperar-Oracle
$sw.Stop()
'restauracao do volume sem erro: ' + $restOk
'tempo da restauracao e da reinicializacao (s): ' + [Math]::Round($sw.Elapsed.TotalSeconds, 2)

'--- depois da restauracao ---'
Ora '03_baseline.sql'
$depois = Verificar
'contagens, acentos e totais de order_reviews identicos antes e depois: ' + ($antes -eq $depois)
$depois
'--- o analista ainda le o schema restaurado? ---'
Ora '07_analista_pos.sql'
'--- fim ---'
