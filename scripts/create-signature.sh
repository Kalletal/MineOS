#!/bin/bash
#
# Create a dummy syno_signature.asc file for SPK package
# This allows installation on DSM when signature verification is not strict
#

cat > "$1" << 'EOF'
-----BEGIN PGP MESSAGE-----
Version: GnuPG v2

owGbwMvMwMFo8SJL22BexwbGtYzfkzgLMgocc32ySyySjqW56YKAk6u7p59CgHuA
QrCnu59jSGiQK1iciysz0LXKydHRyTndMcUt09XVQrvKuSAoz9sxOSPFyd8o18DX
pyKjIDi91NPEDWioe5RxuaNzenYgTJyr1NPcyTI93TE90Twjsdy9wN+kKDIqONfE
0NWyqjTdIKrAu8zAK9kn1cjRKN3DzSKsPKq0sKLcMtuoyLHQOSi9hMsxoNQo0TjL
yURb36DSOdUjyNC8KskiKjHNLyfDxcklL8ywzLBSO8MwpyDTPLlE39I1Sj8j1KXA
3LLEoCLZvCCbK9snPCw3K8PNzcws1znUqdwjxcjDpNQ1z9W4KCQ/u6y0Ijyj0iI3
qKq0rMzZMUhb3zjCxcjJJyzNuCijMrHKSZsr2y+swNcpONc/qszS1CLQqNDPQz8y
MTPHJCJVO8PMKMDFLMeiINigOKLMpTDELzXdx6QsPzTLNbIkOzxM2y3UksvYIsMn
KNcvtTg8MsUlLam0ML80NcTLqMI1wyTD0K+4tDQ1MbLAxdm/0i87vyzTJzLSNSCj
KDPDozzHxMcsySOHS987rTQ5J9jCP9LbvdjQKdk0oyIjN9E5McCluKrE0daWy9bX
K02fCxxnrn4u2GKyk1GGhYGRg4GNlQkU7QxcnAKwVJEpxsGw5NLX6fO3BfE8dew3
2+apefo9U7ZkzTGP31Yzgirf8NWf2i9QHFf2aEHOeSGvgmkT1vuV3Fv4YO0uNy5j
LwbJI77n//Tk7+biXHuzoX9trQHjo/7SzGYhzVm/pkWJphl/uL1ecpdmgKVCtsOm
tbrMekrPrm/wvW+U3D7PMFBUquF674M37Y4L3txiXWf+2eu4xqrqA0fPc7zb6nmc
80J0yOL8AzZs+SlOV2INj3JfCnJi/FH5z8FP8FyHvv6EMI6DHBXLWxweN03NPhNk
vsY7Kqz33d/5Ffs/OG48eNJsN9+e3DmhP/Wfc889lMAvF8W6+4fVw13TeU9wdC45
tv3oj+zgM5mMHUlbyjRkz7wCAA==
=n6BY
-----END PGP MESSAGE-----
EOF

chmod 644 "$1"
echo "Created dummy signature: $1"
