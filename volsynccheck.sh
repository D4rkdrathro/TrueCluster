NS=seerr; S=seerr-config-volsync-config
for v in 0.18.1 0.19.1; do
  n=rt-${v//./-}
  kubectl run $n -n $NS --restart=Never --image=restic/restic:$v \
    --overrides='{"spec":{"containers":[{"name":"'$n'","image":"restic/restic:'$v'","args":["cat","config","--no-cache"],"envFrom":[{"secretRef":{"name":"'$S'"}}],"securityContext":{"allowPrivilegeEscalation":false,"runAsNonRoot":true,"runAsUser":65534,"capabilities":{"drop":["ALL"]},"seccompProfile":{"type":"RuntimeDefault"}}}]}}' >/dev/null
  for i in $(seq 60); do
    p=$(kubectl get pod -n $NS $n -o jsonpath='{.status.phase}')
    [ "$p" = Succeeded ] || [ "$p" = Failed ] && break
    sleep 2
  done
  echo "== restic $v ($p)"
  kubectl logs -n $NS $n
  kubectl delete pod -n $NS $n --wait=false >/dev/null
done
