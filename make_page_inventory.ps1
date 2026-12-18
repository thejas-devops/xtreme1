Add-Type -AssemblyName System.IO.Compression.FileSystem
$out = Join-Path (Get-Location) 'xtreme1-page-locations.xlsx'
if (Test-Path $out) { Remove-Item -LiteralPath $out }
$main = @(
@('Page','Route','Source file'),
@('Home / recents','/recents/index','frontend/main/src/views/recents/recents/index.vue'),
@('Dataset list','/datasets/list','frontend/main/src/views/datasets/datasetList/index.vue'),
@('Dataset content','/datasets/data','frontend/main/src/views/datasets/datasetContent/index.vue'),
@('Dataset detail','/datasets/detail','frontend/main/src/views/datasets/datasetDetail/index.vue'),
@('Dataset overview','/datasets/overview','frontend/main/src/views/datasets/datasetOverview/index.vue'),
@('Dataset classes','/datasets/class','frontend/main/src/views/datasets/datasetOntology/OntologyClass.vue'),
@('Dataset classifications','/datasets/classification','frontend/main/src/views/datasets/datasetOntology/Classification.vue'),
@('Dataset scenario search','/datasets/searchScenario','frontend/main/src/views/datasets/datasetSearch/searchScenario.vue'),
@('Models list','/models/list','frontend/main/src/views/models/modelList/index.vue'),
@('Model detail','/models/detail','frontend/main/src/views/models/modelDetail/index.vue'),
@('Ontology center','/ontology/center','frontend/main/src/views/ontology/center/index.vue'),
@('Ontology classes','/ontology/class','frontend/main/src/views/ontology/classes/OntologyClass.vue'),
@('Ontology classifications','/ontology/classification','frontend/main/src/views/ontology/classes/Classification.vue'),
@('Ontology scenarios','/ontology/scenario','frontend/main/src/views/ontology/scenario/index.vue'),
@('Profile','/profile/index','frontend/main/src/views/profile/profile/index.vue'),
@('Team','/team/index','frontend/main/src/views/team/team/index.vue'),
@('Claims / tasks','/claim/index','frontend/main/src/views/claim/claim/index.vue'),
@('Claim detail','/claim/detail','frontend/main/src/views/claim/claimDetail/index.vue'),
@('API settings','/api/index','frontend/main/src/views/sys/Api/index.vue'),
@('Billing','/biling/index','frontend/main/src/views/recents/recents/index.vue'),
@('Login','/login','frontend/main/src/views/sys/login/Login.vue'),
@('Google redirect','/google','frontend/main/src/views/sys/login/GoogleRedirect.vue'),
@('Password reset','/reset','frontend/main/src/views/sys/login/ResetPage.vue'),
@('Redirect handler','/redirect/:path(.*)','frontend/main/src/views/sys/redirect/index.vue'),
@('Not found','/:path(.*)*','frontend/main/src/views/sys/exception/Exception.vue')
)
$views = @(@('Vue component file','Relative path')) + @(Get-ChildItem 'frontend/main/src/views' -Recurse -Filter '*.vue' | ForEach-Object { @($_.Name, $_.FullName.Substring((Get-Location).Path.Length + 1).Replace('\','/')) })
$apps = @(@('Separate app','Entry file','Notes'),@('Image annotation','frontend/image-tool/src/App.vue','Standalone frontend app'),@('Point cloud annotation','frontend/pc-tool/src/App.vue','Standalone frontend app'),@('Text annotation','frontend/text-tool/src/App.vue','Standalone frontend app'))
$sheets = @($main,$views,$apps)
$names = @('Main routes','All view files','Annotation apps')
$utf8 = [System.Text.UTF8Encoding]::new($false)
$fs = [System.IO.File]::Open($out,[System.IO.FileMode]::Create)
$zip = [System.IO.Compression.ZipArchive]::new($fs,[System.IO.Compression.ZipArchiveMode]::Create)
function AddEntry($name,$content) { $e=$zip.CreateEntry($name); $w=[System.IO.StreamWriter]::new($e.Open(),$utf8); $w.Write($content); $w.Dispose() }
AddEntry '[Content_Types].xml' '<?xml version="1.0" encoding="UTF-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/><Override PartName="/xl/worksheets/sheet2.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/><Override PartName="/xl/worksheets/sheet3.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/></Types>'
AddEntry '_rels/.rels' '<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>'
AddEntry 'xl/workbook.xml' '<?xml version="1.0" encoding="UTF-8"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="Main routes" sheetId="1" r:id="rId1"/><sheet name="All view files" sheetId="2" r:id="rId2"/><sheet name="Annotation apps" sheetId="3" r:id="rId3"/></sheets></workbook>'
AddEntry 'xl/_rels/workbook.xml.rels' '<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet2.xml"/><Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet3.xml"/></Relationships>'
for ($i=0; $i -lt $sheets.Count; $i++) {
  $rows = [System.Collections.Generic.List[string]]::new(); $rowNum=0
  foreach ($row in $sheets[$i]) { $rowNum++; $cells=[System.Collections.Generic.List[string]]::new(); for ($j=0; $j -lt $row.Count; $j++) { $col=[char](65+$j); $val=[System.Security.SecurityElement]::Escape([string]$row[$j]); $cells.Add("<c r=`"$col$rowNum`" t=`"inlineStr`"><is><t xml:space=`"preserve`">$val</t></is></c>") }; $rows.Add("<row r=`"$rowNum`">$($cells -join '')</row>") }
  AddEntry "xl/worksheets/sheet$($i+1).xml" "<?xml version=`"1.0`" encoding=`"UTF-8`"?><worksheet xmlns=`"http://schemas.openxmlformats.org/spreadsheetml/2006/main`"><sheetData>$($rows -join '')</sheetData></worksheet>"
}
$zip.Dispose(); $fs.Dispose()
Write-Output $out
