
# 创建一个nginx deployment + service
kubectl create deployment test-nginx --image=nginx
kubectl expose deployment test-nginx --port=80 --type=ClusterIP

# 创建一个ingress ---> nginx service
kubectl apply -f test-ingress.yaml

# 4. 查看证书状态
kubectl get certificates

