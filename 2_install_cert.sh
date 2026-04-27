token='''''
# 1. 创建cloudflare api秘钥
kubectl create secret generic cloudflare-api-token-secret \
  -n cert-manager \
  --from-literal=api-token='$token'

# 2. 创建证书发型器
kubectl apply -f cluster-issuer.yaml


# 3. 创建ingress验证下
kubectl apply -f test-ingress.yaml


# 4. 查看证书状态
kubectl get certificates

