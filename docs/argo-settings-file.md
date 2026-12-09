# Argo settings file

This category's ApplicationSet makes one Argo app per settings file at `helm/<app>/argo/<release>.yaml`; a chart with several releases has one file per release.

- `namespace`: the namespace the release deploys to.
- `clusterValues`: each value of the wrapped chart that takes a domain or cluster detail, with the `global` key it's filled from, since a wrapped chart knows nothing of our `global` keys.
- `syncOptions` and `ignoreDifferences`: Argo's own settings, for only what this app needs.
