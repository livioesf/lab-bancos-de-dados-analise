# Missao 04 (MySQL 8.4): acesso e permissoes, backup completo, incidente (DROP DATABASE) e restauracao.
# Rodar na raiz do repositorio, com o Docker Desktop ativo. O usuario analista recebe uma senha aleatoria que nao e mostrada nem gravada.
$pasta = 'missao-04-suporte\mysql'
$chars = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'
$ana = (-join ((1..16) | ForEach-Object { $chars[(Get-Random -Maximum $chars.Length)] })) + 'Aa1'

function Root($arq) {
  Get-Content (Join-Path $pasta $arq) -Raw | docker exec -i lab-mysql sh -c 'MYSQL_PWD=$MYSQL_ROOT_PASSWORD mysql -uroot -t --default-character-set=utf8mb4 olist'
}
function Contagem {
  (Get-Content 'missao-01-postgresql\contagem.sql' -Raw | docker exec -i lab-mysql sh -c 'MYSQL_PWD=$MYSQL_ROOT_PASSWORD mysql -uroot -t olist' 2>$null | Out-String)
}

for ($i = 0; $i -lt 40; $i++) {
  docker exec lab-mysql sh -c 'MYSQL_PWD=$MYSQL_ROOT_PASSWORD mysqladmin ping -uroot --silent' 2>$null | Out-Null
  if ($LASTEXITCODE -eq 0) { break }
  Start-Sleep -Seconds 5
}

'--- 01 acesso: cria o usuario analista (somente leitura) ---'
Get-Content (Join-Path $pasta '01_acesso.sql') -Raw | docker exec -i -e ('ANALISTA_PWD=' + $ana) lab-mysql sh -c 'sed s/__PWD__/$ANALISTA_PWD/ | MYSQL_PWD=$MYSQL_ROOT_PASSWORD mysql -uroot -t olist'
'--- 02 testes executados como analista ---'
Get-Content (Join-Path $pasta '02_teste_analista.sql') -Raw | docker exec -i -e ('ANALISTA_PWD=' + $ana) lab-mysql sh -c 'MYSQL_PWD=$ANALISTA_PWD mysql -uanalista -f -t olist'
'--- baseline antes do backup ---'
Root '03_baseline.sql'
$antes = Contagem
'--- backup completo (mysqldump) ---'
$b = Measure-Command { docker exec lab-mysql sh -c 'MYSQL_PWD=$MYSQL_ROOT_PASSWORD mysqldump -uroot --single-transaction --routines --triggers --databases olist -r /tmp/olist_mysql.sql' 2>$null }
'tempo do backup (s): ' + [Math]::Round($b.TotalSeconds, 2)
docker cp lab-mysql:/tmp/olist_mysql.sql backups\olist_mysql.sql
'tamanho do backup (bytes): ' + (Get-Item backups\olist_mysql.sql).Length
'--- incidente: DROP DATABASE olist ---'
'DROP DATABASE olist;' | docker exec -i lab-mysql sh -c 'MYSQL_PWD=$MYSQL_ROOT_PASSWORD mysql -uroot'
'SELECT COUNT(*) FROM olist.orders;' | docker exec -i lab-mysql sh -c 'MYSQL_PWD=$MYSQL_ROOT_PASSWORD mysql -uroot'
'--- restauracao a partir do backup guardado no computador ---'
docker cp backups\olist_mysql.sql lab-mysql:/tmp/olist_mysql_restore.sql
$r = Measure-Command { docker exec lab-mysql sh -c 'MYSQL_PWD=$MYSQL_ROOT_PASSWORD mysql -uroot < /tmp/olist_mysql_restore.sql' 2>$null }
'tempo da restauracao (s): ' + [Math]::Round($r.TotalSeconds, 2)
'--- depois da restauracao ---'
Root '03_baseline.sql'
$depois = Contagem
'contagens das nove tabelas identicas antes e depois: ' + ($antes -eq $depois)
$depois
'--- o analista ainda le o banco restaurado? ---'
'SELECT COUNT(*) AS linhas_vistas_pelo_analista FROM order_reviews;' | docker exec -i -e ('ANALISTA_PWD=' + $ana) lab-mysql sh -c 'MYSQL_PWD=$ANALISTA_PWD mysql -uanalista -t olist'
'--- fim ---'
