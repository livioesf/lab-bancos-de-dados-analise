# Missao 04 (PostgreSQL 16): acesso e permissoes, backup, incidente (DROP TABLE) e restauracao de uma tabela.
# Rodar na raiz do repositorio, com o Docker Desktop ativo.
$pasta = 'missao-04-suporte\postgresql'
function Psql($arq, $usuario) {
  Get-Content (Join-Path $pasta $arq) -Raw | docker exec -i lab-postgres psql -U $usuario -d olist
}
New-Item -ItemType Directory -Force 'backups' | Out-Null
for ($i = 0; $i -lt 30; $i++) { docker exec lab-postgres pg_isready -U lab_admin -d olist 2>$null | Out-Null; if ($LASTEXITCODE -eq 0) { break }; Start-Sleep -Seconds 3 }

'--- 01 acesso: papel analista (somente leitura) ---'
Psql '01_acesso.sql' 'lab_admin'
'--- 02 testes executados como analista ---'
Psql '02_teste_analista.sql' 'analista'
'--- baseline antes do backup ---'
Psql '03_baseline.sql' 'lab_admin'
'--- backup (pg_dump -Fc) ---'
$sw = [System.Diagnostics.Stopwatch]::StartNew()
docker exec lab-postgres pg_dump -U lab_admin -d olist -Fc -f /tmp/olist_m4.dump
$sw.Stop()
'tempo do backup (s): ' + [Math]::Round($sw.Elapsed.TotalSeconds, 2)
docker cp lab-postgres:/tmp/olist_m4.dump backups\olist_m4.dump
'tamanho do backup (bytes): ' + (Get-Item backups\olist_m4.dump).Length
'--- incidente: DROP TABLE order_reviews ---'
docker exec lab-postgres psql -U lab_admin -d olist -c "DROP TABLE order_reviews"
docker exec lab-postgres psql -U lab_admin -d olist -c "SELECT COUNT(*) FROM order_reviews"
'--- restauracao da tabela a partir do backup guardado no computador ---'
docker cp backups\olist_m4.dump lab-postgres:/tmp/olist_m4_restore.dump
$sw = [System.Diagnostics.Stopwatch]::StartNew()
docker exec lab-postgres pg_restore -U lab_admin -d olist -t order_reviews --exit-on-error /tmp/olist_m4_restore.dump
$sw.Stop()
'tempo da restauracao (s): ' + [Math]::Round($sw.Elapsed.TotalSeconds, 2)
'--- chaves estrangeiras logo depois do pg_restore -t (esperado: 5, a de order_reviews nao volta) ---'
Psql '05_conta_fk.sql' 'lab_admin'
'--- 04 recria a chave estrangeira ---'
Psql '04_corrigir_fk.sql' 'lab_admin'
'--- depois da restauracao ---'
Psql '03_baseline.sql' 'lab_admin'
'--- o analista le a tabela restaurada? ---'
docker exec lab-postgres psql -U analista -d olist -c "SELECT COUNT(*) AS linhas_vistas_pelo_analista FROM order_reviews"
'--- fim ---'
