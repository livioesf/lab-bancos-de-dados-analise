# Missao 03 (Oracle AI Database 26ai Free): executa o fluxo completo do Oracle.
# Rodar na raiz do repositorio, com o Docker Desktop ativo. Recria o usuario olist do zero (os outros bancos nao sao afetados).
$pasta = 'missao-03-dialetos\oracle'

function Ora($arq) {
  (Get-Content (Join-Path $pasta $arq) -Raw) -replace "`r", '' | docker exec -i lab-oracle sh -c 'sed s/__PWD__/$ORACLE_PWD/ | sqlplus -s /nolog'
  if ($LASTEXITCODE -ne 0) { throw ('Erro na etapa ' + $arq) }
}

# O leitor de CSV falha com quebras de linha dentro das aspas (order_reviews): gera um arquivo intermediario com delimitadores raros
# e troca as quebras de linha dentro das aspas por <CR> e <LF>; a carga devolve as quebras com REPLACE.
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

docker compose up -d oracle
for ($i = 0; $i -lt 60; $i++) {
  $t = ("WHENEVER SQLERROR EXIT FAILURE`nCONNECT sys/`"__PWD__`"@//localhost:1521/FREEPDB1 AS SYSDBA`nEXIT`n" | docker exec -i lab-oracle sh -c 'sed s/__PWD__/$ORACLE_PWD/ | sqlplus -s /nolog' 2>&1 | Out-String); if ($t -notmatch 'ORA-125') { break }
  Start-Sleep -Seconds 5
}
'--- 00 tablespace, usuario e diretorio ---'
Ora '00_criar_usuario.sql'
'--- 01 criar tabelas ---'
Ora '01_criar_tabelas.sql'
'--- preparar o arquivo intermediario das avaliacoes ---'
Preparar-Reviews
'--- 02 carregar dados (tabelas externas) ---'
Ora '02_carregar_dados.sql'
Remove-Item (Join-Path (Get-Location) 'dados\reviews_intermediario.tmp') -ErrorAction SilentlyContinue
'--- 03 chaves estrangeiras ---'
Ora '03_chaves_estrangeiras.sql'
'--- 04 verificacoes ---'
Ora '04_verificar.sql'
'--- fim ---'

