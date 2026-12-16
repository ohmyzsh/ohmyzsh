# Kubectl plugin

This plugin adds completion for the [Kubernetes cluster manager](https://kubernetes.io/docs/reference/kubectl/kubectl/),
as well as some aliases for common kubectl commands.

To use it, add `kubectl` to the plugins array in your zshrc file:

```zsh
plugins=(... kubectl)
```

## Aliases

| Alias    | Command                                                 | Description                                                                                      |
| :------- | :------------------------------------------------------ | :----------------------------------------------------------------------------------------------- |
| k        | `kubectl`                                               | The kubectl command                                                                              |
| kca      | `kubectl --all-namespaces`                              | The kubectl command targeting all namespaces                                                     |
| kaf      | `kubectl apply -f`                                      | Apply a YML file                                                                                 |
| kapk     | `kubectl apply -k`                                      | Apply a kustomization directory                                                                  |
| keti     | `kubectl exec -ti`                                      | Drop into an interactive terminal on a container                                                 |
|          |                                                         | **Manage configuration quickly to switch contexts between local, dev and staging**               |
| kcuc     | `kubectl config use-context`                            | Set the current-context in a kubeconfig file                                                     |
| kcsc     | `kubectl config set-context`                            | Set a context entry in kubeconfig                                                                |
| kcdc     | `kubectl config delete-context`                         | Delete the specified context from the kubeconfig                                                 |
| kccc     | `kubectl config current-context`                        | Display the current-context                                                                      |
| kcrc     | `kubectl config rename-context`                         | Rename a context from the kubeconfig file                                                        |
| kcgc     | `kubectl config get-contexts`                           | List of contexts available                                                                       |
|          |                                                         | **General aliases**                                                                              |
| kdel     | `kubectl delete`                                        | Delete resources by filenames, stdin, resources and names, or by resources and label selector    |
| kdelf    | `kubectl delete -f`                                     | Delete a pod using the type and name specified in -f argument                                    |
| kdelk    | `kubectl delete -k`                                     | Delete all resources defined in a kustomization directory                                        |
| kge      | `kubectl get events --sort-by=".lastTimestamp"`         | Get events (sorted by timestamp)                                                                 |
| kgew     | `kubectl get events --watch --sort-by=".lastTimestamp"` | Get events and watch as they occur (sorted by timestamp)                                         |
| kg       | `kubectl get`                                           | Get one or more resources                                                                        |
| kd       | `kubectl describe`                                      | Describe one or more resources in detail                                                         |
|          |                                                         | **Pod management**                                                                               |
| kgp      | `kubectl get pods`                                      | List all pods in ps output format                                                                |
| kgpl     | `kgp -l`                                                | Get pods by label. Example: `kgpl "app=myapp" -n myns`                                           |
| kgpn     | `kgp -n`                                                | Get pods by namespace. Example: `kgpn kube-system`                                               |
| kgpsl    | `kubectl get pods --show-labels`                        | List all pods in ps output format with labels                                                    |
| kgpa     | `kubectl get pods --all-namespaces`                     | List all pods in ps output format across all namespaces                                          |
| kgpw     | `kgp --watch`                                           | After listing/getting the requested object, watch for changes                                    |
| kgpwide  | `kgp -o wide`                                           | Output in plain-text format with any additional information. For pods, the node name is included |
| kgpall   | `kubectl get pods --all-namespaces -o wide`             | List all pods across all namespaces in wide output format (including node name)                  |
| kep      | `kubectl edit pods`                                     | Edit pods from the default editor                                                                |
| kdp      | `kubectl describe pods`                                 | Describe all pods                                                                                |
| kdelp    | `kubectl delete pods`                                   | Delete all pods matching passed arguments                                                        |
|          |                                                         | **Service management**                                                                           |
| kgs      | `kubectl get svc`                                       | List all services in ps output format                                                            |
| kgsa     | `kubectl get svc --all-namespaces`                      | List all services across all namespaces                                                          |
| kgsw     | `kgs --watch`                                           | After listing all services, watch for changes                                                    |
| kgswide  | `kgs -o wide`                                           | After listing all services, output in plain-text format with any additional information          |
| kes      | `kubectl edit svc`                                      | Edit services(svc) from the default editor                                                       |
| kds      | `kubectl describe svc`                                  | Describe all services in detail                                                                  |
| kdels    | `kubectl delete svc`                                    | Delete all services matching passed argument                                                     |
|          |                                                         | **Ingress management**                                                                           |
| kgi      | `kubectl get ingress`                                   | List ingress resources in ps output format                                                       |
| kgia     | `kubectl get ingress --all-namespaces`                  | List ingress resources across all namespaces                                                     |
| kei      | `kubectl edit ingress`                                  | Edit ingress resource from the default editor                                                    |
| kdi      | `kubectl describe ingress`                              | Describe ingress resource in detail                                                              |
| kdeli    | `kubectl delete ingress`                                | Delete ingress resources matching passed argument                                                |
|          |                                                         | **Namespace management**                                                                         |
| kgns     | `kubectl get namespaces`                                | List the current namespaces in a cluster                                                         |
| kcn      | `kubectl config set-context --current --namespace`      | Change current namespace                                                                         |
| kcgetns  | `kubectl config view --minify -o jsonpath={.contexts[0].context.namespace}`          | Get the current context's namespace                                 |
| kens     | `kubectl edit namespace`                                | Edit namespace resource from the default editor                                                  |
| kdns     | `kubectl describe namespace`                            | Describe namespace resource in detail                                                            |
| kdelns   | `kubectl delete namespace`                              | Delete the namespace. WARNING! This deletes everything in the namespace                          |
|          |                                                         | **ConfigMap management**                                                                         |
| kgcm     | `kubectl get configmaps`                                | List the configmaps in ps output format                                                          |
| kgcma    | `kubectl get configmaps --all-namespaces`               | List configmaps across all namespaces                                                            |
| kecm     | `kubectl edit configmap`                                | Edit configmap resource from the default editor                                                  |
| kdcm     | `kubectl describe configmap`                            | Describe configmap resource in detail                                                            |
| kdelcm   | `kubectl delete configmap`                              | Delete the configmap                                                                             |
|          |                                                         | **Secret management**                                                                            |
| kgsec    | `kubectl get secret`                                    | Get secret for decoding                                                                          |
| kgseca   | `kubectl get secret --all-namespaces`                   | List secrets across all namespaces                                                               |
| kesec    | `kubectl edit secret`                                   | Edit secret resource                                                                             |
| kdsec    | `kubectl describe secret`                               | Describe secret resource in detail                                                               |
| kdelsec  | `kubectl delete secret`                                 | Delete the secret                                                                                |
| kdecsec  | `kubectl get secret -o go-template=…`                   | Decode and display the values in a Secret. Example: `kdecsec my-secret`                           |
|          |                                                         | **Deployment management**                                                                        |
| kgd      | `kubectl get deployment`                                | Get the deployment                                                                               |
| kgda     | `kubectl get deployment --all-namespaces`               | List deployments across all namespaces                                                           |
| kgdw     | `kgd --watch`                                           | After getting the deployment, watch for changes                                                  |
| kgdwide  | `kgd -o wide`                                           | After getting the deployment, output in plain-text format with any additional information        |
| ked      | `kubectl edit deployment`                               | Edit deployment resource from the default editor                                                 |
| kdd      | `kubectl describe deployment`                           | Describe deployment resource in detail                                                           |
| kdeld    | `kubectl delete deployment`                             | Delete the deployment                                                                            |
| ksd      | `kubectl scale deployment`                              | Scale a deployment                                                                               |
| krsd     | `kubectl rollout status deployment`                     | Check the rollout status of a deployment                                                         |
| krrd     | `kubectl rollout restart deployment`                    | Rollout restart a deployment                                                                     |
| kres     | `kubectl set env $@ REFRESHED_AT=...`                   | Recreate all pods in deployment with zero-downtime                                               |
|          |                                                         | **Rollout management**                                                                           |
| kgrs     | `kubectl get replicaset`                                | List all ReplicaSets `rs` created by the deployment                                              |
| kdrs     | `kubectl describe replicaset`                           | Describe ReplicaSet in detail                                                                    |
| kers     | `kubectl edit replicaset`                               | Edit ReplicaSet from the default editor                                                          |
| krh      | `kubectl rollout history`                               | Check the revisions of this deployment                                                           |
| kru      | `kubectl rollout undo`                                  | Rollback to the previous revision                                                                |
|          |                                                         | **Port forwarding**                                                                              |
| kpf      | `kubectl port-forward`                                  | Forward one or more local ports to a pod                                                         |
|          |                                                         | **Tools for accessing all information**                                                          |
| kga      | `kubectl get all`                                       | List all resources in ps format                                                                  |
| kgaa     | `kubectl get all --all-namespaces`                      | List the requested object(s) across all namespaces                                               |
|          |                                                         | **Logs**                                                                                         |
| kl       | `kubectl logs`                                          | Print the logs for a container or resource                                                       |
| kl1h     | `kubectl logs --since 1h`                               | Print logs from the last hour for a container or resource                                        |
| kl1m     | `kubectl logs --since 1m`                               | Print logs from the last minute for a container or resource                                      |
| kl1s     | `kubectl logs --since 1s`                               | Print logs from the last second for a container or resource                                      |
| klf      | `kubectl logs -f`                                       | Stream the logs for a container or resource (follow)                                             |
| klf1h    | `kubectl logs --since 1h -f`                            | Stream logs from the last hour for a container or resource (follow)                              |
| klf1m    | `kubectl logs --since 1m -f`                            | Stream logs from the last minute for a container or resource (follow)                            |
| klf1s    | `kubectl logs --since 1s -f`                            | Stream logs from the last second for a container or resource (follow)                            |
|          |                                                         | **File copy**                                                                                    |
| kcp      | `kubectl cp`                                            | Copy files and directories to and from containers                                                |
|          |                                                         | **Node management**                                                                              |
| kgno     | `kubectl get nodes`                                     | List the nodes in ps output format                                                               |
| kgnosl   | `kubectl get nodes --show-labels`                       | List the nodes in ps output format with labels                                                   |
| kgnow    | `kubectl get nodes --watch`                             | List the nodes, then watch for status changes (e.g. Ready/NotReady, cordoned, added or removed)  |
| keno     | `kubectl edit node`                                     | Edit nodes resource from the default editor                                                      |
| kdno     | `kubectl describe node`                                 | Describe node resource in detail                                                                 |
| kdelno   | `kubectl delete node`                                   | Delete the node                                                                                  |
|          |                                                         | **Persistent Volume Claim management**                                                           |
| kgpvc    | `kubectl get pvc`                                       | List all PVCs                                                                                    |
| kgpvca   | `kubectl get pvc --all-namespaces`                      | List all PVCs across all namespaces                                                              |
| kgpvcw   | `kgpvc --watch`                                         | After listing/getting the requested object, watch for changes                                    |
| kepvc    | `kubectl edit pvc`                                      | Edit pvcs from the default editor                                                                |
| kdpvc    | `kubectl describe pvc`                                  | Describe all pvcs                                                                                |
| kdelpvc  | `kubectl delete pvc`                                    | Delete all pvcs matching passed arguments                                                        |
|          |                                                         | **Endpoints management**                                                                         |
| kgep     | `kubectl get endpoints`                                 | List all endpoints                                                                               |
| kgepa    | `kubectl get endpoints --all-namespaces`                | List all endpoints across all namespaces                                                         |
| kdep     | `kubectl describe endpoints`                            | Describe endpoints in detail                                                                     |
|          |                                                         | **StatefulSets management**                                                                      |
| kgss     | `kubectl get statefulset`                               | List the statefulsets in ps format                                                               |
| kgssa    | `kubectl get statefulset --all-namespaces`              | List statefulsets across all namespaces                                                          |
| kgssw    | `kgss --watch`                                          | After getting the list of statefulsets, watch for changes                                        |
| kgsswide | `kgss -o wide`                                          | After getting the statefulsets, output in plain-text format with any additional information      |
| kess     | `kubectl edit statefulset`                              | Edit statefulset resource from the default editor                                                |
| kdss     | `kubectl describe statefulset`                          | Describe statefulset resource in detail                                                          |
| kdelss   | `kubectl delete statefulset`                            | Delete the statefulset                                                                           |
| ksss     | `kubectl scale statefulset`                             | Scale a statefulset                                                                              |
| krsss    | `kubectl rollout status statefulset`                    | Check the rollout status of a statefulset                                                        |
| krrss    | `kubectl rollout restart statefulset`                   | Rollout restart a statefulset                                                                    |
|          |                                                         | **Service Accounts management**                                                                  |
| kdsa     | `kubectl describe sa`                                   | Describe a service account in details                                                            |
| kdelsa   | `kubectl delete sa`                                     | Delete the service account                                                                       |
|          |                                                         | **DaemonSet management**                                                                         |
| kgds     | `kubectl get daemonset`                                 | List all DaemonSets in ps output format                                                          |
| kgdsa    | `kubectl get daemonset --all-namespaces`                | List all DaemonSets across all namespaces                                                        |
| kgdsw    | `kgds --watch`                                          | After listing all DaemonSets, watch for changes                                                  |
| keds     | `kubectl edit daemonset`                                | Edit DaemonSets from the default editor                                                          |
| kdds     | `kubectl describe daemonset`                            | Describe all DaemonSets in detail                                                                |
| kdelds   | `kubectl delete daemonset`                              | Delete all DaemonSets matching passed argument                                                   |
|          |                                                         | **CronJob management**                                                                           |
| kgcj     | `kubectl get cronjob`                                   | List all CronJobs in ps output format                                                            |
| kecj     | `kubectl edit cronjob`                                  | Edit CronJob from the default editor                                                             |
| kdcj     | `kubectl describe cronjob`                              | Describe a CronJob in details                                                                    |
| kdelcj   | `kubectl delete cronjob`                                | Delete the CronJob                                                                               |
|          |                                                         | **Job management**                                                                               |
| kgj      | `kubectl get job`                                       | List all Job in ps output format                                                                 |
| kej      | `kubectl edit job`                                      | Edit a Job in details                                                                            |
| kdj      | `kubectl describe job`                                  | Describe the Job                                                                                 |
| kdelj    | `kubectl delete job`                                    | Delete the Job                                                                                   |

## Wrappers

This plugin provides 3 wrappers to colorize kubectl output in JSON and YAML using various tools (which must be installed):

- `kj`: JSON, colorized with [`jq`](https://stedolan.github.io/jq/).
- `kjx`: JSON, colorized with [`fx`](https://github.com/antonmedv/fx).
- `ky`: YAML, colorized with [`yh`](https://github.com/andreazorzetto/yh).
