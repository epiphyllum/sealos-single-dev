tar -zxvf sealos_5.1.1_linux_amd64.tar.gz
mv image-cri-shim /usr/bin
mv lvscare /usr/bin
mv sealctl /usr/bin
mv sealos /usr/bin

#######################################
# 1 系统设置
#######################################
# 关闭 swap（永久）
swapoff -a
sed -i '/swap/s/^/#/' /etc/fstab

# 关闭防火墙（可选，开发机建议）
systemctl stop firewalld
systemctl disable firewalld

# 安装ipvsadm
apt install ipvsadm


#######################################
# 2 安装
#######################################
sealos run \
  registry.cn-shanghai.aliyuncs.com/labring/kubernetes:v1.29.9 \
  registry.cn-shanghai.aliyuncs.com/labring/helm:v3.9.4 \
  registry.cn-shanghai.aliyuncs.com/labring/cilium:v1.13.4 \
  registry.cn-shanghai.aliyuncs.com/labring/cert-manager:v1.15.0 \
  --single

# 安装higress, 指定用NodePort, 并指定http, https的端口
sealos run \
  registry.cn-shanghai.aliyuncs.com/labring/higress:v2.0.1 \
  --env HIGRESS_GATEWAY_SERVICE_TYPE=NodePort \
  --env HIGRESS_GATEWAY_HTTP_NODE_PORT=30080 \
  --env HIGRESS_GATEWAY_HTTPS_NODE_PORT=30443


# kubernetes的NodePort只能设置为30000-32767之间, 所以需要转发下
# 80 端口转发到 30080,  443 端口转发到 30443
iptables -t nat -A PREROUTING -p tcp --dport 80  -j REDIRECT --to-port 30080
iptables -t nat -A PREROUTING -p tcp --dport 443 -j REDIRECT --to-port 30443


#######################################
# 3. 普通用户也能使用 kubectl
#######################################
mkdir -p $HOME/.kube
cp /etc/kubernetes/admin.conf $HOME/.kube/config
chown $(id -u):$(id -g) $HOME/.kube/config

# 4. 调整higress启动可能资源不足
kubectl patch deployment higress-gateway    -n higress-system --type json -p '[{"op":"remove","path":"/spec/template/spec/containers/0/resources"}]'
kubectl patch deployment higress-controller -n higress-system --type json -p '[{"op":"remove","path":"/spec/template/spec/containers/0/resources"}]'
kubectl patch deployment higress-console    -n higress-system --type json -p '[{"op":"remove","path":"/spec/template/spec/containers/0/resources"}]'


# 将Loadbalancer --> NodPort
# kubectl patch svc higress-gateway -n higress-system -p '{"spec":{"type":"NodePort"}}'


#######################################
# 5. 验证集群
#######################################
# 节点状态（应该是 Ready）
kubectl get nodes

# 所有系统 Pod 全部 Running
kubectl get pods -A

# 查看集群信息
kubectl cluster-info


