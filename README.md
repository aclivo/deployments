# deployments

What runs in the cluster. Code lives in each service's own repository; this one says which version runs, and how.

| Path | What it is |
| --- | --- |
| `charts/service/` | The Helm chart every service shares: blue-green release, checks, traces, profiles, public address |
| `apps/<service>/values.yaml` | What is specific to a service. All settings: [`charts/service/values.yaml`](charts/service/values.yaml) |
| `argocd/<service>.yaml` | Tells Argo CD to deploy it |

Everything here is public, so never add passwords or tokens.

## Release a version

1. In the service's repository, merge the change into `main`, then tag it: `git tag v1.2.3 && git push origin v1.2.3`.
2. Within 5 minutes, Tekton tests and builds that tag. Wait for it at https://tekton.arqdevops.com.
3. Here, change `version` in `apps/<service>/values.yaml` in a pull request, and merge it.

The new version gets visitors only after passing its checks, and goes back by itself if they fail in the 2 minutes after.

## Go back

Revert the pull request that changed `version`. The old image is still in the registry.

## Add a service

1. Create `apps/<service>/values.yaml`, with at least `version` and one check. Set `host` only if it should be public.
2. Copy `argocd/hello-world.yaml` to `argocd/<service>.yaml` and change the names. The name of the service, its namespace and its folder must be the same.
3. Add the service to Tekton's watcher, so its tags are built.
4. After the merge, once: `kubectl apply -f argocd/<service>.yaml`.

## Change the chart

A change to the chart reaches **every service** when it is merged. The `Check` on each pull request lists what changes in each one. If it touches the pods, every service makes a new blue-green release.
