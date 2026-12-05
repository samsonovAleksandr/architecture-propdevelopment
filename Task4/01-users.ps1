$ErrorActionPreference = 'Stop'
$profileName = 'prop-sprint5'
$openssl = (Get-Command openssl -ErrorAction SilentlyContinue).Source
if (!$openssl) { $openssl = "$env:ProgramFiles/Git/usr/bin/openssl.exe" }
if (!(Test-Path $openssl)) { throw 'Требуется OpenSSL' }

function kube {
    & kubectl --context $profileName @args
    if ($LASTEXITCODE) { throw 'Ошибка kubectl' }
}

$cluster = (kube config view --minify -o json | ConvertFrom-Json).clusters[0].cluster
$dir = Join-Path ([Environment]::GetFolderPath('UserProfile')) 'prop-sprint5-users'
New-Item -ItemType Directory -Force $dir | Out-Null
$config = "$dir/request.cnf"
Set-Content -LiteralPath $config -Encoding ascii -Value "[req]`ndistinguished_name=subject`n[subject]"
$users = @(
    @('housing-analyst', 'housing-viewers'),
    @('housing-engineer', 'housing-operators'),
    @('housing-security', 'housing-security-readers')
)
foreach ($entry in $users) {
    $user, $group = $entry
    $id = "$user-$([guid]::NewGuid().ToString('N'))"
    $key = "$dir/$id.key"
    $req = "$dir/$id.csr"
    $cert = "$dir/$id.crt"
    & $openssl req -config $config -new -newkey rsa:2048 -nodes -subj "/CN=$user/O=$group" -keyout $key -out $req
    if ($LASTEXITCODE) { throw 'Ошибка создания ключа' }
    $request = [Convert]::ToBase64String([IO.File]::ReadAllBytes($req))
    @"
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: $id
spec:
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 86400
  request: $request
  usages: ["client auth"]
"@ | kubectl --context $profileName create -f -
    if ($LASTEXITCODE) { throw 'Ошибка отправки CSR' }
    kube certificate approve $id
    kube wait "--for=jsonpath={.status.certificate}" "csr/$id" --timeout=60s
    $issued = kube get csr $id -o 'jsonpath={.status.certificate}'
    [IO.File]::WriteAllBytes($cert, [Convert]::FromBase64String($issued))
    $cfg = "$dir/$user.config"
    kube --kubeconfig $cfg config set-cluster $profileName "--server=$($cluster.server)" "--certificate-authority=$($cluster.'certificate-authority')" --embed-certs=true
    kube --kubeconfig $cfg config set-credentials $user "--client-key=$key" "--client-certificate=$cert" --embed-certs=true
    kube --kubeconfig $cfg config set-context $user --cluster=$profileName --user=$user --namespace=housing
    kube --kubeconfig $cfg config use-context $user
    Remove-Item -LiteralPath $key,$req,$cert
}
