# coredns-app

A Helm chart for CoreDNS

**Homepage:** <https://github.com/giantswarm/coredns-app>

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| name | string | `"coredns"` | Name used for the CoreDNS workload and its resources. |
| namespace | string | `"kube-system"` | Namespace the CoreDNS resources are deployed into. |
| serviceType | string | `"managed"` | Giant Swarm service type label applied to the resources. |
| securityContext | object | `{"runAsGroup":null,"runAsUser":null}` | Pod-level security context for the CoreDNS containers. |
| securityContext.runAsUser | string | `nil` | UID the CoreDNS process runs as. Defaults to userID when unset. |
| securityContext.runAsGroup | string | `nil` | GID the CoreDNS process runs as. Defaults to groupID when unset. |
| service | object | `{"clusterIP":null}` | Configuration for the CoreDNS Service. |
| service.clusterIP | string | `nil` | Cluster IP of the DNS Service. Defaults to cluster.kubernetes.DNS.IP when unset. |
| image | object | `{"name":"giantswarm/coredns","registry":"gsoci.azurecr.io","tag":"1.15.0"}` | Container image for CoreDNS. |
| image.registry | string | `"gsoci.azurecr.io"` | Image registry. |
| image.name | string | `"giantswarm/coredns"` | Image repository. |
| image.tag | string | `"1.15.0"` | Image tag. |
| ports | object | `{"dns":{"name":"dns","port":53,"targetPort":1053},"metrics":{"port":null},"prometheus":null}` | Ports exposed by CoreDNS. |
| ports.dns | object | `{"name":"dns","port":53,"targetPort":1053}` | DNS port configuration. |
| ports.dns.name | string | `"dns"` | Port name. |
| ports.dns.targetPort | int | `1053` | Container port CoreDNS listens on. |
| ports.dns.port | int | `53` | Service port exposed for DNS. |
| ports.metrics | object | `{"port":null}` | Prometheus metrics port configuration. |
| ports.metrics.port | string | `nil` | Port for the Prometheus metrics endpoint. Defaults to 9153 when unset. |
| ports.prometheus | string | `nil` | DEPRECATED: use ports.metrics.port. Port for the Prometheus metrics endpoint. |
| resources | object | `{"limits":{"memory":"1Gi"},"requests":{"cpu":"250m","memory":"512Mi"}}` | Resource requests and limits for the CoreDNS containers. |
| resources.limits | object | `{"memory":"1Gi"}` | Resource limits. |
| resources.limits.memory | string | `"1Gi"` | Memory limit. |
| resources.requests | object | `{"cpu":"250m","memory":"512Mi"}` | Resource requests. |
| resources.requests.cpu | string | `"250m"` | CPU request. |
| resources.requests.memory | string | `"512Mi"` | Memory request. |
| ciliumNetworkPolicy | object | `{"egress":[],"enabled":true,"ingress":[]}` | CiliumNetworkPolicy settings. |
| ciliumNetworkPolicy.enabled | bool | `true` | Render a CiliumNetworkPolicy. When false, a plain NetworkPolicy is rendered instead. |
| ciliumNetworkPolicy.egress | list | `[]` | Replaces the default CiliumNetworkPolicy egress rules when set. |
| ciliumNetworkPolicy.ingress | list | `[]` | Replaces the default CiliumNetworkPolicy ingress rules when set. |
| updateStrategy | object | `{"rollingUpdate":{"maxSurge":null,"maxUnavailable":null},"type":null}` | Update strategy shared by the CoreDNS Deployments, kept for backward compatibility. Set keys take precedence over controlPlane.updateStrategy and workers.updateStrategy. |
| updateStrategy.type | string | `nil` | Update strategy type. |
| updateStrategy.rollingUpdate | object | `{"maxSurge":null,"maxUnavailable":null}` | Rolling update parameters. |
| updateStrategy.rollingUpdate.maxUnavailable | string | `nil` | Maximum number of pods that can be unavailable during the update. |
| updateStrategy.rollingUpdate.maxSurge | string | `nil` | Maximum number of pods created above the desired count during the update. |
| podDisruptionBudget | object | `{"maxUnavailable":"25%"}` | Pod disruption budget for the CoreDNS workloads. |
| podDisruptionBudget.maxUnavailable | string | `"25%"` | Maximum number of pods that can be unavailable to voluntary disruptions. |
| hpa | object | `{"behavior":{"scaleDown":{"stabilizationWindowSeconds":1800}},"enabled":true,"maxReplicas":50,"metrics":[],"minReplicas":2,"targetCPUUtilizationPercentage":80,"targetMemoryUtilizationPercentage":0}` | Horizontal Pod Autoscaler configuration. |
| hpa.enabled | bool | `true` | Enable the HorizontalPodAutoscaler. |
| hpa.minReplicas | int | `2` | Minimum number of replicas. |
| hpa.maxReplicas | int | `50` | Maximum number of replicas. |
| hpa.targetCPUUtilizationPercentage | int | `80` | Target average CPU utilization percentage. |
| hpa.targetMemoryUtilizationPercentage | int | `0` | Target average memory utilization percentage. Set to 0 to disable the memory metric. |
| hpa.metrics | list | `[]` | Additional custom metrics for the HPA (autoscaling/v2 metric objects). |
| hpa.behavior | object | `{"scaleDown":{"stabilizationWindowSeconds":1800}}` | Scaling behavior. The stabilization window restricts replica-count flapping when the scaling metrics keep fluctuating. |
| hpa.behavior.scaleDown | object | `{"stabilizationWindowSeconds":1800}` | Scale-down behavior. |
| hpa.behavior.scaleDown.stabilizationWindowSeconds | int | `1800` | Seconds to consider while scaling down to prevent flapping. |
| controlPlane | object | `{"enabled":null,"nodeSelector":{"node-role.kubernetes.io/control-plane":""},"tolerations":[{"effect":"NoSchedule","key":"node-role.kubernetes.io/master","operator":"Exists"},{"effect":"NoSchedule","key":"node-role.kubernetes.io/control-plane","operator":"Exists"},{"key":"node.cloudprovider.kubernetes.io/uninitialized","operator":"Exists"}],"updateStrategy":{"rollingUpdate":{"maxSurge":1,"maxUnavailable":0},"type":"RollingUpdate"}}` | Control-plane CoreDNS instance configuration. |
| controlPlane.enabled | string | `nil` | Whether to deploy the control-plane CoreDNS instance. Defaults to mastersInstance.enabled for backward compatibility. |
| controlPlane.nodeSelector | object | `{"node-role.kubernetes.io/control-plane":""}` | Node selector for the control-plane CoreDNS instance. |
| controlPlane.tolerations | list | `[{"effect":"NoSchedule","key":"node-role.kubernetes.io/master","operator":"Exists"},{"effect":"NoSchedule","key":"node-role.kubernetes.io/control-plane","operator":"Exists"},{"key":"node.cloudprovider.kubernetes.io/uninitialized","operator":"Exists"}]` | Tolerations for the control-plane CoreDNS instance. |
| controlPlane.updateStrategy | object | `{"rollingUpdate":{"maxSurge":1,"maxUnavailable":0},"type":"RollingUpdate"}` | Update strategy for the control-plane Deployment. Overridden by the keys set in updateStrategy. |
| controlPlane.updateStrategy.type | string | `"RollingUpdate"` | Update strategy type. rollingUpdate is ignored with Recreate. |
| controlPlane.updateStrategy.rollingUpdate | object | `{"maxSurge":1,"maxUnavailable":0}` | Rolling update parameters. |
| controlPlane.updateStrategy.rollingUpdate.maxUnavailable | int | `0` | Maximum number of pods that can be unavailable during the update. Falls back to 1 when maxSurge is 0. |
| controlPlane.updateStrategy.rollingUpdate.maxSurge | int | `1` | Maximum number of pods created above the desired count during the update. |
| workers | object | `{"updateStrategy":{"rollingUpdate":{"maxSurge":"25%","maxUnavailable":"25%"},"type":"RollingUpdate"}}` | Workers CoreDNS instance configuration. |
| workers.updateStrategy | object | `{"rollingUpdate":{"maxSurge":"25%","maxUnavailable":"25%"},"type":"RollingUpdate"}` | Update strategy for the workers Deployment. Overridden by the keys set in updateStrategy. |
| workers.updateStrategy.type | string | `"RollingUpdate"` | Update strategy type. rollingUpdate is ignored with Recreate. |
| workers.updateStrategy.rollingUpdate | object | `{"maxSurge":"25%","maxUnavailable":"25%"}` | Rolling update parameters. |
| workers.updateStrategy.rollingUpdate.maxUnavailable | string | `"25%"` | Maximum number of pods that can be unavailable during the update. Falls back to 1 when maxSurge is 0. |
| workers.updateStrategy.rollingUpdate.maxSurge | string | `"25%"` | Maximum number of pods created above the desired count during the update. |
| coredns | object | `{"additionalLocalZones":null,"additionalZones":[],"cluster":{"cache":{"denial":{"capacity":9984,"minTTL":null,"ttl":5},"disable":{"denial":null,"denialZones":[],"success":null,"successZones":[]},"keepttl":false,"prefetch":{"amount":null,"duration":null,"percentage":null},"serveStale":{"duration":null,"enabled":false,"refreshMode":null,"verifyTimeout":null},"servfail":{"duration":null},"success":{"capacity":9984,"minTTL":null,"ttl":null},"ttl":null,"zones":[]},"domains":null,"kubernetes":{"apiserverBurst":null,"apiserverMaxInflight":null,"apiserverQPS":null,"endpoint":null,"endpointPodNames":false,"fallthrough":false,"fallthroughZones":[],"ignoreEmptyService":false,"kubeconfig":{"context":null,"path":null},"labels":null,"multicluster":[],"namespaceLabels":null,"namespaces":[],"noendpoints":false,"pods":"verified","startupTimeout":null,"tls":{"ca":null,"cert":null,"key":null},"ttl":null},"loadbalance":null,"log":null,"podCIDR":null,"serviceCIDR":null,"template":{"filterAAAA":{"class":"ANY","rcode":"NOERROR","type":"AAAA"}}},"custom":"","public":{"autopath":"","cache":{"denial":{"capacity":9984,"minTTL":null,"ttl":5},"disable":{"denial":null,"denialZones":[],"success":null,"successZones":[]},"keepttl":false,"prefetch":{"amount":null,"duration":null,"percentage":null},"serveStale":{"duration":null,"enabled":false,"refreshMode":null,"verifyTimeout":null},"servfail":{"duration":"0"},"success":{"capacity":9984,"minTTL":null,"ttl":null},"ttl":null,"zones":[]},"forward":{"dohMethod":null,"except":[],"expire":null,"failfastAllUnhealthyUpstreams":false,"failover":[],"forceTCP":false,"healthCheck":null,"maxAge":null,"maxConcurrent":null,"maxConnectAttempts":null,"maxFails":null,"maxIdleConns":null,"next":[],"nextOnNodata":false,"policy":null,"preferUDP":false,"resolver":[],"tls":{"ca":null,"cert":null,"enabled":false,"key":null},"tlsServername":null,"to":[]},"loadbalance":null,"log":null,"template":{"filterAAAA":{"class":"ANY","rcode":"NOERROR","type":"AAAA"}}}}` | CoreDNS Corefile configuration. Cache, log and loadbalance are configured per zone, so different zones can behave differently. A zone that omits cache falls back to the built-in defaults (success 9984 30 / denial 9984 5), with the success TTL falling back to the deprecated configmap.cache first; a zone that omits log/loadbalance falls back to the deprecated configmap.log / loadbalancePolicy, then to denial+error / round_robin. |
| coredns.public | object | `{"autopath":"","cache":{"denial":{"capacity":9984,"minTTL":null,"ttl":5},"disable":{"denial":null,"denialZones":[],"success":null,"successZones":[]},"keepttl":false,"prefetch":{"amount":null,"duration":null,"percentage":null},"serveStale":{"duration":null,"enabled":false,"refreshMode":null,"verifyTimeout":null},"servfail":{"duration":"0"},"success":{"capacity":9984,"minTTL":null,"ttl":null},"ttl":null,"zones":[]},"forward":{"dohMethod":null,"except":[],"expire":null,"failfastAllUnhealthyUpstreams":false,"failover":[],"forceTCP":false,"healthCheck":null,"maxAge":null,"maxConcurrent":null,"maxConnectAttempts":null,"maxFails":null,"maxIdleConns":null,"next":[],"nextOnNodata":false,"policy":null,"preferUDP":false,"resolver":[],"tls":{"ca":null,"cert":null,"enabled":false,"key":null},"tlsServername":null,"to":[]},"loadbalance":null,"log":null,"template":{"filterAAAA":{"class":"ANY","rcode":"NOERROR","type":"AAAA"}}}` | The "." zone — external/public DNS served by the forward plugin. |
| coredns.public.cache | object | `{"denial":{"capacity":9984,"minTTL":null,"ttl":5},"disable":{"denial":null,"denialZones":[],"success":null,"successZones":[]},"keepttl":false,"prefetch":{"amount":null,"duration":null,"percentage":null},"serveStale":{"duration":null,"enabled":false,"refreshMode":null,"verifyTimeout":null},"servfail":{"duration":"0"},"success":{"capacity":9984,"minTTL":null,"ttl":null},"ttl":null,"zones":[]}` | Cache plugin configuration for this zone (https://coredns.io/plugins/cache/). |
| coredns.public.cache.ttl | string | `nil` | Top-level TTL cap applied before the success/denial checks (seconds). |
| coredns.public.cache.zones | list | `[]` | Cache ZONES — limit caching to these zones. Empty means the server-block zones. |
| coredns.public.cache.success | object | `{"capacity":9984,"minTTL":null,"ttl":null}` | Caching of positive (success) responses. |
| coredns.public.cache.success.capacity | int | `9984` | Maximum number of cached positive responses. |
| coredns.public.cache.success.ttl | string | `nil` | Max TTL for positive responses (seconds). Omit to fall back to the deprecated configmap.cache, then to 30. |
| coredns.public.cache.success.minTTL | string | `nil` | Min TTL for positive responses (seconds). |
| coredns.public.cache.denial | object | `{"capacity":9984,"minTTL":null,"ttl":5}` | Caching of negative (NXDOMAIN/NODATA) responses. |
| coredns.public.cache.denial.capacity | int | `9984` | Maximum number of cached negative responses. |
| coredns.public.cache.denial.ttl | int | `5` | Max TTL for negative responses (seconds). |
| coredns.public.cache.denial.minTTL | string | `nil` | Min TTL for negative responses (seconds). |
| coredns.public.cache.prefetch | object | `{"amount":null,"duration":null,"percentage":null}` | Prefetch popular entries before they expire. |
| coredns.public.cache.prefetch.amount | string | `nil` | Prefetch when at least this many requests are received (enables prefetch). |
| coredns.public.cache.prefetch.duration | string | `nil` | Only prefetch if the item was requested within this duration. |
| coredns.public.cache.prefetch.percentage | string | `nil` | Only prefetch if this percentage of the TTL remains (requires duration). |
| coredns.public.cache.serveStale | object | `{"duration":null,"enabled":false,"refreshMode":null,"verifyTimeout":null}` | Serve stale answers while refreshing in the background. |
| coredns.public.cache.serveStale.enabled | bool | `false` | Enable serving stale answers. |
| coredns.public.cache.serveStale.duration | string | `nil` | How long stale answers may be served. |
| coredns.public.cache.serveStale.refreshMode | string | `nil` | Refresh mode. |
| coredns.public.cache.serveStale.verifyTimeout | string | `nil` | With refreshMode verify — max wait for upstream verify before serving stale. |
| coredns.public.cache.servfail | object | `{"duration":"0"}` | SERVFAIL caching. |
| coredns.public.cache.servfail.duration | string | `"0"` | How long to cache SERVFAIL responses. "0" disables it: CoreDNS 1.15 also caches the SERVFAIL it returns on an upstream timeout, so a single lost upstream query would fail every client of that name for the duration. |
| coredns.public.cache.disable | object | `{"denial":null,"denialZones":[],"success":null,"successZones":[]}` | Selectively disable caching. |
| coredns.public.cache.disable.success | string | `nil` | Disable caching of positive responses. |
| coredns.public.cache.disable.successZones | list | `[]` | Limit the success disable to these zones. |
| coredns.public.cache.disable.denial | string | `nil` | Disable caching of negative responses. |
| coredns.public.cache.disable.denialZones | list | `[]` | Limit the denial disable to these zones. |
| coredns.public.cache.keepttl | bool | `false` | Preserve original TTLs instead of counting them down. |
| coredns.public.forward | object | `{"dohMethod":null,"except":[],"expire":null,"failfastAllUnhealthyUpstreams":false,"failover":[],"forceTCP":false,"healthCheck":null,"maxAge":null,"maxConcurrent":null,"maxConnectAttempts":null,"maxFails":null,"maxIdleConns":null,"next":[],"nextOnNodata":false,"policy":null,"preferUDP":false,"resolver":[],"tls":{"ca":null,"cert":null,"enabled":false,"key":null},"tlsServername":null,"to":[]}` | Forward plugin configuration (https://coredns.io/plugins/forward/). The FROM is always ".". Only a representative subset of parameters is wired up today; leave a key unset to keep the CoreDNS default. |
| coredns.public.forward.to | list | `[]` | Upstream DNS servers (the forward TO targets). Empty means use /etc/resolv.conf. |
| coredns.public.forward.except | list | `[]` | except NAMES — domains to pass through unforwarded. |
| coredns.public.forward.forceTCP | bool | `false` | force_tcp — always use TCP to the upstream. |
| coredns.public.forward.preferUDP | bool | `false` | prefer_udp — try UDP first even for queries received over TCP. |
| coredns.public.forward.expire | string | `nil` | expire — close idle upstream connections after this duration. |
| coredns.public.forward.maxAge | string | `nil` | max_age — replace connections after this total lifetime. Must not be less than expire. |
| coredns.public.forward.maxIdleConns | string | `nil` | max_idle_conns — idle connections cached per upstream (0 = unlimited). |
| coredns.public.forward.maxFails | string | `nil` | max_fails — consecutive failed health checks before marking an upstream down. |
| coredns.public.forward.maxConnectAttempts | string | `nil` | max_connect_attempts — cap on connect attempts per request (0 = no cap). |
| coredns.public.forward.dohMethod | string | `nil` | doh_method — HTTP method for DoH requests. |
| coredns.public.forward.tls | object | `{"ca":null,"cert":null,"enabled":false,"key":null}` | tls CERT KEY CA — set cert+key, ca, all three, or enabled for bare tls. |
| coredns.public.forward.tls.enabled | bool | `false` | Emit bare "tls" (system CAs, no client auth). |
| coredns.public.forward.tls.cert | string | `nil` | Client cert file path. |
| coredns.public.forward.tls.key | string | `nil` | Client key file path. |
| coredns.public.forward.tls.ca | string | `nil` | CA cert file path. |
| coredns.public.forward.tlsServername | string | `nil` | tls_servername NAME — expected server cert name (e.g. dns.quad9.net). |
| coredns.public.forward.policy | string | `nil` | policy — upstream selection policy. |
| coredns.public.forward.healthCheck | string | `nil` | health_check DURATION [no_rec] [domain FQDN]. |
| coredns.public.forward.maxConcurrent | string | `nil` | max_concurrent — maximum number of concurrent queries to forward. |
| coredns.public.forward.next | list | `[]` | next RCODE... — run the next forward plugin on these rcodes (e.g. [NXDOMAIN]). |
| coredns.public.forward.nextOnNodata | bool | `false` | next_on_nodata — run the next forward plugin on empty NOERROR answers. |
| coredns.public.forward.failfastAllUnhealthyUpstreams | bool | `false` | failfast_all_unhealthy_upstreams — SERVFAIL when all upstreams are down. |
| coredns.public.forward.failover | list | `[]` | failover RCODE... — retry the next upstream on these rcodes (e.g. [SERVFAIL, REFUSED]). |
| coredns.public.forward.resolver | list | `[]` | resolver IP[:PORT]... — resolvers for hostname-based "to" endpoints. |
| coredns.public.log | string | `nil` | CoreDNS log classes for this zone. Omit to fall back to the deprecated configmap.log, then to denial+error. |
| coredns.public.loadbalance | string | `nil` | Load balancing policy. Omit to fall back to the deprecated loadbalancePolicy, then to round_robin. |
| coredns.public.template | object | `{"filterAAAA":{"class":"ANY","rcode":"NOERROR","type":"AAAA"}}` | Named template plugin instances (https://coredns.io/plugins/template/), rendered in key order. Set a name to null to remove it. Per-entry keys: class (default IN), type (required), zones, match, answer, additional, authority, rcode, fallthrough (true or a list of zones). answer/additional/authority are CoreDNS Go templates passed through verbatim; write {{ $var }}, not {{$var}}, which CoreDNS reads as an environment variable. |
| coredns.public.template.filterAAAA | object | `{"class":"ANY","rcode":"NOERROR","type":"AAAA"}` | Answer AAAA queries with an empty NOERROR response. |
| coredns.public.autopath | string | `""` | autopath plugin args, e.g. "@kubernetes". Empty disables autopath. |
| coredns.cluster | object | `{"cache":{"denial":{"capacity":9984,"minTTL":null,"ttl":5},"disable":{"denial":null,"denialZones":[],"success":null,"successZones":[]},"keepttl":false,"prefetch":{"amount":null,"duration":null,"percentage":null},"serveStale":{"duration":null,"enabled":false,"refreshMode":null,"verifyTimeout":null},"servfail":{"duration":null},"success":{"capacity":9984,"minTTL":null,"ttl":null},"ttl":null,"zones":[]},"domains":null,"kubernetes":{"apiserverBurst":null,"apiserverMaxInflight":null,"apiserverQPS":null,"endpoint":null,"endpointPodNames":false,"fallthrough":false,"fallthroughZones":[],"ignoreEmptyService":false,"kubeconfig":{"context":null,"path":null},"labels":null,"multicluster":[],"namespaceLabels":null,"namespaces":[],"noendpoints":false,"pods":"verified","startupTimeout":null,"tls":{"ca":null,"cert":null,"key":null},"ttl":null},"loadbalance":null,"log":null,"podCIDR":null,"serviceCIDR":null,"template":{"filterAAAA":{"class":"ANY","rcode":"NOERROR","type":"AAAA"}}}` | The cluster.local zone — in-cluster DNS served by the kubernetes plugin. |
| coredns.cluster.domains | string | `nil` | Zone names served by this block. Defaults to cluster.kubernetes.clusterDomain when unset. |
| coredns.cluster.serviceCIDR | string | `nil` | Service CIDR for the reverse zone. Defaults to cluster.kubernetes.API.clusterIPRange when unset. |
| coredns.cluster.podCIDR | string | `nil` | Pod CIDR for the reverse zone. Defaults to cluster.calico.CIDR when unset. |
| coredns.cluster.template | object | `{"filterAAAA":{"class":"ANY","rcode":"NOERROR","type":"AAAA"}}` | Named template plugin instances (https://coredns.io/plugins/template/), rendered in key order. Set a name to null to remove it. Per-entry keys: class (default IN), type (required), zones, match, answer, additional, authority, rcode, fallthrough (true or a list of zones). answer/additional/authority are CoreDNS Go templates passed through verbatim; write {{ $var }}, not {{$var}}, which CoreDNS reads as an environment variable. |
| coredns.cluster.template.filterAAAA | object | `{"class":"ANY","rcode":"NOERROR","type":"AAAA"}` | Answer AAAA queries with an empty NOERROR response. |
| coredns.cluster.cache | object | `{"denial":{"capacity":9984,"minTTL":null,"ttl":5},"disable":{"denial":null,"denialZones":[],"success":null,"successZones":[]},"keepttl":false,"prefetch":{"amount":null,"duration":null,"percentage":null},"serveStale":{"duration":null,"enabled":false,"refreshMode":null,"verifyTimeout":null},"servfail":{"duration":null},"success":{"capacity":9984,"minTTL":null,"ttl":null},"ttl":null,"zones":[]}` | Cache plugin configuration for this zone (https://coredns.io/plugins/cache/). |
| coredns.cluster.cache.ttl | string | `nil` | Top-level TTL cap applied before the success/denial checks (seconds). |
| coredns.cluster.cache.zones | list | `[]` | Cache ZONES — limit caching to these zones. Empty means the server-block zones. |
| coredns.cluster.cache.success | object | `{"capacity":9984,"minTTL":null,"ttl":null}` | Caching of positive (success) responses. |
| coredns.cluster.cache.success.capacity | int | `9984` | Maximum number of cached positive responses. |
| coredns.cluster.cache.success.ttl | string | `nil` | Max TTL for positive responses (seconds). Omit to fall back to the deprecated configmap.cache, then to 30. |
| coredns.cluster.cache.success.minTTL | string | `nil` | Min TTL for positive responses (seconds). |
| coredns.cluster.cache.denial | object | `{"capacity":9984,"minTTL":null,"ttl":5}` | Caching of negative (NXDOMAIN/NODATA) responses. |
| coredns.cluster.cache.denial.capacity | int | `9984` | Maximum number of cached negative responses. |
| coredns.cluster.cache.denial.ttl | int | `5` | Max TTL for negative responses (seconds). |
| coredns.cluster.cache.denial.minTTL | string | `nil` | Min TTL for negative responses (seconds). |
| coredns.cluster.cache.prefetch | object | `{"amount":null,"duration":null,"percentage":null}` | Prefetch popular entries before they expire. |
| coredns.cluster.cache.prefetch.amount | string | `nil` | Prefetch when at least this many requests are received (enables prefetch). |
| coredns.cluster.cache.prefetch.duration | string | `nil` | Only prefetch if the item was requested within this duration. |
| coredns.cluster.cache.prefetch.percentage | string | `nil` | Only prefetch if this percentage of the TTL remains (requires duration). |
| coredns.cluster.cache.serveStale | object | `{"duration":null,"enabled":false,"refreshMode":null,"verifyTimeout":null}` | Serve stale answers while refreshing in the background. |
| coredns.cluster.cache.serveStale.enabled | bool | `false` | Enable serving stale answers. |
| coredns.cluster.cache.serveStale.duration | string | `nil` | How long stale answers may be served. |
| coredns.cluster.cache.serveStale.refreshMode | string | `nil` | Refresh mode. |
| coredns.cluster.cache.serveStale.verifyTimeout | string | `nil` | With refreshMode verify — max wait for upstream verify before serving stale. |
| coredns.cluster.cache.servfail | object | `{"duration":null}` | SERVFAIL caching. |
| coredns.cluster.cache.servfail.duration | string | `nil` | How long to cache SERVFAIL responses. |
| coredns.cluster.cache.disable | object | `{"denial":null,"denialZones":[],"success":null,"successZones":[]}` | Selectively disable caching. |
| coredns.cluster.cache.disable.success | string | `nil` | Disable caching of positive responses. |
| coredns.cluster.cache.disable.successZones | list | `[]` | Limit the success disable to these zones. |
| coredns.cluster.cache.disable.denial | string | `nil` | Disable caching of negative responses. |
| coredns.cluster.cache.disable.denialZones | list | `[]` | Limit the denial disable to these zones. |
| coredns.cluster.cache.keepttl | bool | `false` | Preserve original TTLs instead of counting them down. |
| coredns.cluster.kubernetes | object | `{"apiserverBurst":null,"apiserverMaxInflight":null,"apiserverQPS":null,"endpoint":null,"endpointPodNames":false,"fallthrough":false,"fallthroughZones":[],"ignoreEmptyService":false,"kubeconfig":{"context":null,"path":null},"labels":null,"multicluster":[],"namespaceLabels":null,"namespaces":[],"noendpoints":false,"pods":"verified","startupTimeout":null,"tls":{"ca":null,"cert":null,"key":null},"ttl":null}` | Kubernetes plugin configuration (https://coredns.io/plugins/kubernetes/). Leave a key unset to keep the CoreDNS default. |
| coredns.cluster.kubernetes.pods | string | `"verified"` | pods — pod record mode. |
| coredns.cluster.kubernetes.endpoint | string | `nil` | endpoint URL — remote k8s API endpoint (omit for in-cluster). |
| coredns.cluster.kubernetes.tls | object | `{"ca":null,"cert":null,"key":null}` | tls CERT KEY CACERT — for a remote k8s connection. |
| coredns.cluster.kubernetes.tls.cert | string | `nil` | Client cert file path. |
| coredns.cluster.kubernetes.tls.key | string | `nil` | Client key file path. |
| coredns.cluster.kubernetes.tls.ca | string | `nil` | CA cert file path. |
| coredns.cluster.kubernetes.kubeconfig | object | `{"context":null,"path":null}` | kubeconfig KUBECONFIG [CONTEXT] — authenticate via a kubeconfig file. |
| coredns.cluster.kubernetes.kubeconfig.path | string | `nil` | Path to the kubeconfig file. |
| coredns.cluster.kubernetes.kubeconfig.context | string | `nil` | Context within the kubeconfig file. |
| coredns.cluster.kubernetes.apiserverQPS | string | `nil` | apiserver_qps — max queries-per-second to the API server. |
| coredns.cluster.kubernetes.apiserverBurst | string | `nil` | apiserver_burst — max burst size for API server requests. |
| coredns.cluster.kubernetes.apiserverMaxInflight | string | `nil` | apiserver_max_inflight — max concurrent in-flight API server requests. |
| coredns.cluster.kubernetes.ttl | string | `nil` | ttl SECONDS (0–3600). |
| coredns.cluster.kubernetes.endpointPodNames | bool | `false` | endpoint_pod_names — use the pod name instead of the dashed IP. |
| coredns.cluster.kubernetes.noendpoints | bool | `false` | noendpoints — disable endpoint record serving. |
| coredns.cluster.kubernetes.namespaces | list | `[]` | namespaces NAMESPACE... — expose only these namespaces. |
| coredns.cluster.kubernetes.namespaceLabels | string | `nil` | namespace_labels EXPRESSION — expose only namespaces matching the selector. |
| coredns.cluster.kubernetes.labels | string | `nil` | labels EXPRESSION — expose only objects matching the selector. |
| coredns.cluster.kubernetes.ignoreEmptyService | bool | `false` | ignore empty_service — NXDOMAIN for services without ready endpoints. |
| coredns.cluster.kubernetes.fallthrough | bool | `false` | fallthrough — pass unresolved queries to the next plugin (all zones). |
| coredns.cluster.kubernetes.fallthroughZones | list | `[]` | fallthrough ZONES... — limit fallthrough to these zones. |
| coredns.cluster.kubernetes.multicluster | list | `[]` | multicluster ZONES... — MCS-API multicluster zones. |
| coredns.cluster.kubernetes.startupTimeout | string | `nil` | startup_timeout — wait for informer cache sync at startup. |
| coredns.cluster.log | string | `nil` | CoreDNS log classes for this zone. Omit to fall back to the deprecated configmap.log, then to denial+error. |
| coredns.cluster.loadbalance | string | `nil` | Load balancing policy. Omit to fall back to the deprecated loadbalancePolicy, then to round_robin. |
| coredns.additionalZones | list | `[]` | Additional fully-templated local zones. Each entry is its own CoreDNS server block and renders whichever of forward/kubernetes it declares (or both, or neither). Per-entry keys: names (required), cidrs, cache, forward, kubernetes, log, loadbalance, template — same shapes as coredns.public/coredns.cluster. Like the public and cluster zones, template defaults to filterAAAA; set it to null to remove it. An entry with forward and no cache.servfail.duration disables SERVFAIL caching, like the public zone; set it to null for the CoreDNS default. |
| coredns.custom | string | `""` | Raw Corefile snippet appended verbatim at the end of the configuration. |
| coredns.additionalLocalZones | string | `nil` | DEPRECATED: use coredns.additionalZones. Additional local zone names served by the kubernetes plugin with the coredns.cluster settings. |
| adopter | object | `{"enabled":false,"image":"gsoci.azurecr.io/giantswarm/docker-kubectl:1.37.2","tolerations":[{"operator":"Exists"}]}` | Adopter job that takes ownership of pre-existing CoreDNS resources. |
| adopter.enabled | bool | `false` | Enable the adopter job. |
| adopter.image | string | `"gsoci.azurecr.io/giantswarm/docker-kubectl:1.37.2"` | Image used by the adopter job. |
| adopter.tolerations | list | `[{"operator":"Exists"}]` | Tolerations for the adopter job. |
| userID | int | `33` | DEPRECATED: use securityContext.runAsUser. UID the CoreDNS process runs as. |
| groupID | int | `33` | DEPRECATED: use securityContext.runAsGroup. GID the CoreDNS process runs as. |
| mastersInstance | object | `{"enabled":true,"nodeSelector":{"node-role.kubernetes.io/control-plane":""}}` | DEPRECATED: use controlPlane. mastersInstance.enabled stays backward compatible — controlPlane.enabled takes precedence only when explicitly set. |
| mastersInstance.enabled | bool | `true` | Whether to deploy the control-plane CoreDNS instance. |
| mastersInstance.nodeSelector | object | `{"node-role.kubernetes.io/control-plane":""}` | Node selector for the control-plane CoreDNS instance. |
| loadbalancePolicy | string | `"round_robin"` | DEPRECATED: use coredns.<zone>.loadbalance (per-zone). Load balancing policy. |
| tolerations | list | `[{"key":"node.cloudprovider.kubernetes.io/uninitialized","operator":"Exists"},{"key":"node.cluster.x-k8s.io/uninitialized","operator":"Exists"}]` | Tolerations for the CoreDNS workers. |
| additionalLocalZones | string | `nil` | DEPRECATED: use coredns.additionalZones. Additional local zone names, used when coredns.additionalLocalZones is unset. |
| cluster | object | `{"calico":{"CIDR":"192.168.0.0/16"},"kubernetes":{"API":{"clusterIPRange":"172.31.0.0/16"},"DNS":{"IP":"172.31.0.10"},"clusterDomain":"cluster.local"}}` | DEPRECATED: use coredns.cluster.* for Corefile config and service.clusterIP for the DNS service IP. |
| cluster.calico | object | `{"CIDR":"192.168.0.0/16"}` | Calico configuration. |
| cluster.calico.CIDR | string | `"192.168.0.0/16"` | Pod CIDR. |
| cluster.kubernetes | object | `{"API":{"clusterIPRange":"172.31.0.0/16"},"DNS":{"IP":"172.31.0.10"},"clusterDomain":"cluster.local"}` | Kubernetes cluster configuration. |
| cluster.kubernetes.API | object | `{"clusterIPRange":"172.31.0.0/16"}` | API server configuration. |
| cluster.kubernetes.API.clusterIPRange | string | `"172.31.0.0/16"` | Service IP range. |
| cluster.kubernetes.DNS | object | `{"IP":"172.31.0.10"}` | Cluster DNS configuration. |
| cluster.kubernetes.DNS.IP | string | `"172.31.0.10"` | Cluster DNS service IP. |
| cluster.kubernetes.clusterDomain | string | `"cluster.local"` | Cluster DNS domain. |
| configmap | object | `{"autopath":null,"cache":30,"custom":"","forward":null,"forwardOptions":null,"log":"denial\nerror\n"}` | DEPRECATED: use coredns.* instead. coredns.public.cache.success.ttl / coredns.cluster.cache.success.ttl replace configmap.cache; coredns.<zone>.log replaces configmap.log; coredns.public.forward.to replaces configmap.forward; coredns.public.forward.* replaces configmap.forwardOptions; coredns.public.autopath replaces configmap.autopath; coredns.custom replaces configmap.custom. |
| configmap.cache | int | `30` | DEPRECATED: use coredns.<zone>.cache.success.ttl. Success cache TTL (seconds), applied to every zone that leaves its own success TTL unset. |
| configmap.custom | string | `""` | DEPRECATED: use coredns.custom. Raw Corefile snippet. |
| configmap.log | string | `"denial\nerror\n"` | DEPRECATED: use coredns.<zone>.log. Newline-separated log classes. |
| configmap.forward | string | `nil` | DEPRECATED: use coredns.public.forward.to. Forward directive (see https://coredns.io/plugins/forward/), e.g. ". 192.168.1.1 /etc/resolv.conf". |
| configmap.forwardOptions | string | `nil` | DEPRECATED: use coredns.public.forward. Newline-separated forward plugin options. |
| configmap.autopath | string | `nil` | DEPRECATED: use coredns.public.autopath. autopath plugin args, e.g. "@kubernetes". |
