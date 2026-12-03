# Missao 04 (SQL Server 2022): acesso e permissoes, backup completo, incidente (DROP DATABASE) e restauracao.
# Rodar na raiz do repositorio, com o Docker Desktop ativo. O login analista recebe uma senha aleatoria que nao e mostrada nem gravada.
$pasta = 'missao-04-suporte\sqlserver'
$chars = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'
$ana = (-join ((1..16) | ForEach-Object { $chars[(Get-Random -Maximum $chars.Length)] })) + 'Aa1'
$sa = 'SQLCMDPASSWORD=$MSSQL_SA_PASSWORD /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C'

function Sa($arq, $banco) {
  $cmd = $sa
  if ($banco) { $cmd = $cmd + ' -d ' + $banco }
  Get-Content (Join-Path $pasta $arq) -Raw | docker exec -i lab-sqlserver sh -c $cmd
}
function Contagem {
  ((Get-Content 'missao-01-postgresql\contagem.sql' -Raw) + "`r`nGO`r`n") | docker exec -i lab-sqlserver sh -c ($sa + ' -d olist') 2>$null | Out-String
}
function Analista($texto) {
  $texto | docker exec -i -e ('ANALISTA_PWD=' + $ana) lab-sqlserver sh -c 'SQLCMDPASSWORD=$ANALISTA_PWD /opt/mssql-tools18/bin/sqlcmd -S localhost -U analista -C -d olist'
}

# espera todos os bancos ficarem ONLINE (depois de ligar o container, o SQL Server aceita conexoes antes de terminar a recuperacao)
for ($i = 0; $i -lt 60; $i++) {
  $r = ("SET NOCOUNT ON; SELECT COUNT(*) FROM sys.databases WHERE state_desc <> 'ONLINE';`r`nGO`r`n" | docker exec -i lab-sqlserver sh -c ($sa + ' -h -1 -W') 2>$null | Where-Object { $_ -match '^\d+$' } | Select-Object -First 1)
  if ($r -eq '0') { break }
  Start-Sleep -Seconds 5
}
docker exec lab-sqlserver mkdir -p /var/opt/mssql/backup

'--- 01 acesso: cria o login e o usuario analista (somente leitura) ---'
Get-Content (Join-Path $pasta '01_acesso.sql') -Raw | docker exec -i -e ('ANALISTA_PWD=' + $ana) lab-sqlserver sh -c 'sed s/__PWD__/$ANALISTA_PWD/ | SQLCMDPASSWORD=$MSSQL_SA_PASSWORD /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -b'
'--- 02 testes executados como analista ---'
Analista (Get-Content (Join-Path $pasta '02_teste_analista.sql') -Raw)
'--- baseline antes do backup ---'
Sa '03_baseline.sql' 'olist'
$antes = Contagem
'--- backup completo com CHECKSUM e verificacao ---'
$sw = [System.Diagnostics.Stopwatch]::StartNew()
Sa '04_backup.sql' $null
$sw.Stop()
'tempo do backup e da verificacao (s): ' + [Math]::Round($sw.Elapsed.TotalSeconds, 2)
docker cp lab-sqlserver:/var/opt/mssql/backup/olist_m4.bak backups\olist_sqlserver.bak
'tamanho do backup (bytes): ' + (Get-Item backups\olist_sqlserver.bak).Length
'--- incidente: DROP DATABASE olist ---'
Sa '05_incidente.sql' $null
'--- restauracao a partir do backup guardado no computador ---'
docker exec lab-sqlserver sh -c 'rm -f /var/opt/mssql/data/olist.mdf /var/opt/mssql/data/olist_log.ldf /var/opt/mssql/backup/olist_restore.bak'
docker cp backups\olist_sqlserver.bak lab-sqlserver:/var/opt/mssql/backup/olist_restore.bak
docker exec -u root lab-sqlserver sh -c 'chown mssql:root /var/opt/mssql/backup/olist_restore.bak; chmod 644 /var/opt/mssql/backup/olist_restore.bak'
$sw = [System.Diagnostics.Stopwatch]::StartNew()
Sa '06_restauracao.sql' $null
$sw.Stop()
'tempo da restauracao (s): ' + [Math]::Round($sw.Elapsed.TotalSeconds, 2)
'--- depois da restauracao ---'
Sa '03_baseline.sql' 'olist'
$depois = Contagem
'contagens das nove tabelas identicas antes e depois: ' + ($antes -eq $depois)
$depois
'--- o analista ainda le o banco restaurado? ---'
Analista ("SET NOCOUNT ON; SELECT COUNT(*) AS linhas_vistas_pelo_analista FROM order_reviews;`r`nGO`r`n")
'--- fim ---'
