# Missao 03 (SQL Server 2022): executa o fluxo completo do SQL Server.
# Rodar na raiz do repositorio, com o Docker Desktop ativo. Recria o banco olist do zero (o PostgreSQL nao e afetado).
$sq = 'SQLCMDPASSWORD=$MSSQL_SA_PASSWORD /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -b'
$pasta = 'missao-03-dialetos\sqlserver'

function Sql($arq, $banco) {
  $cmd = $sq
  if ($banco) { $cmd = $cmd + ' -d ' + $banco }
  Get-Content (Join-Path $pasta $arq) -Raw | docker exec -i lab-sqlserver sh -c $cmd
  if ($LASTEXITCODE -ne 0) { throw ('Erro na etapa ' + $arq) }
}

# O leitor de CSV do SQL Server falha em order_reviews (erro 7301) e funde linhas em branco dentro dos comentarios.
# Solucao: gerar um arquivo intermediario com delimitadores raros e trocar as quebras de linha dentro das aspas por <CR> e <LF>.
function Preparar-Reviews {
  $csharp = @(
    'using System.Text;',
    'public static class CsvTok {',
    '  public static string Tokenize(string s) {',
    '    StringBuilder sb = new StringBuilder(s.Length + 200000);',
    '    bool inQ = false;',
    '    for (int i = 0; i < s.Length; i++) {',
    '      int c = s[i];',
    '      if (c == 34) { inQ = !inQ; sb.Append((char)c); }',
    '      else if (inQ && c == 13) { sb.Append("<CR>"); }',
    '      else if (inQ && c == 10) { sb.Append("<LF>"); }',
    '      else { sb.Append((char)c); }',
    '    }',
    '    return sb.ToString();',
    '  }',
    '}'
  ) -join "`n"
  if (-not ([System.Management.Automation.PSTypeName]'CsvTok').Type) { Add-Type -TypeDefinition $csharp }
  Add-Type -AssemblyName Microsoft.VisualBasic
  $src = Join-Path (Get-Location) 'dados\olist_order_reviews_dataset.csv'
  $dst = Join-Path (Get-Location) 'dados\reviews_intermediario.tmp'
  $txt = [System.IO.File]::ReadAllText($src, (New-Object System.Text.UTF8Encoding($false)))
  $tok = [CsvTok]::Tokenize($txt)
  $parser = New-Object Microsoft.VisualBasic.FileIO.TextFieldParser((New-Object System.IO.StringReader($tok)))
  $parser.TextFieldType = [Microsoft.VisualBasic.FileIO.FieldType]::Delimited
  $parser.SetDelimiters(',')
  $parser.HasFieldsEnclosedInQuotes = $true
  $parser.TrimWhiteSpace = $false
  $null = $parser.ReadFields()
  $sw = New-Object System.IO.StreamWriter($dst, $false, (New-Object System.Text.UTF8Encoding($false)))
  $n = 0
  while (-not $parser.EndOfData) {
    $f = $parser.ReadFields()
    $sw.Write(($f -join '<|>') + '<#>')
    $n++
  }
  $parser.Close()
  $sw.Close()
  'arquivo intermediario de avaliacoes: ' + $n + ' linhas'
}

docker compose up -d sqlserver
for ($i = 0; $i -lt 30; $i++) {
  docker exec lab-sqlserver sh -c "SQLCMDPASSWORD=`$MSSQL_SA_PASSWORD /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -Q 'SELECT 1'" 2>$null | Out-Null
  if ($LASTEXITCODE -eq 0) { break }
  Start-Sleep -Seconds 5
}

# Espera todos os bancos ficarem ONLINE (depois de ligar o container, o SQL Server aceita conexoes antes de terminar a recuperacao dos bancos)
for ($i = 0; $i -lt 60; $i++) {
  $r = "SET NOCOUNT ON; SELECT COUNT(*) FROM sys.databases WHERE state_desc <> 'ONLINE';`r`nGO`r`n" | docker exec -i lab-sqlserver sh -c ($sq + ' -h -1 -W') | Where-Object { $_ -match '^\d+$' } | Select-Object -First 1
  if ($r -eq '0') { break }
  Start-Sleep -Seconds 5
}
'--- 00 criar banco (collation UTF-8) ---'
Sql '00a_remover_banco.sql' $null
# Se o banco foi removido mas os arquivos ficaram no disco (arquivos orfaos), o CREATE DATABASE falha com Msg 5170; remove-os (o banco e recriado a partir dos CSV)
docker exec lab-sqlserver sh -c 'rm -f /var/opt/mssql/data/olist.mdf /var/opt/mssql/data/olist_log.ldf'
Sql '00_criar_banco.sql' $null
'--- 01 criar tabelas ---'
Sql '01_criar_tabelas.sql' 'olist'
'--- 02 carregar dados (menos order_reviews) ---'
Sql '02_carregar_dados.sql' 'olist'
'--- 03 chaves estrangeiras ---'
Sql '03_chaves_estrangeiras.sql' 'olist'
'--- preparar e carregar order_reviews ---'
Preparar-Reviews
Sql '02b_carregar_reviews.sql' 'olist'
Remove-Item (Join-Path (Get-Location) 'dados\reviews_intermediario.tmp') -ErrorAction SilentlyContinue
'--- 04 corrigir acentos (UTF-8 lido como CP437) ---'
Sql '04_corrigir_utf8.sql' 'olist'
'--- 15 restaurar quebras de linha das avaliacoes ---'
Sql '15_restaurar_quebras.sql' 'olist'
'--- 08 remover retorno de carro da traducao de categorias ---'
Sql '08_corrigir_quebra_de_linha.sql' 'olist'
'--- verificacoes ---'
$c = ((Get-Content 'missao-01-postgresql\contagem.sql' -Raw) + "`r`nGO`r`n") | docker exec -i lab-sqlserver sh -c ($sq + ' -d olist')
$c
Sql '12_verificar_reviews.sql' 'olist'
Sql '05_verificar_utf8.sql' 'olist'
'--- fim ---'


