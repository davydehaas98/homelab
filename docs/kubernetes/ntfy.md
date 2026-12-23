# ntfy

Source: [`kubernetes/tools/ntfy/`](https://github.com/davydehaas98/homelab/tree/main/kubernetes/tools/ntfy)

Push notifications at <https://ntfy.davydehaas.dev>, for Alertmanager among others. Access is denied without a user or token, both kept in `user.db`
on the volume:

```shell
kubectl -n ntfy exec -it ntfy-0 -- ntfy user add --role=admin <user>
kubectl -n ntfy exec -it ntfy-0 -- ntfy token add <user>
```

A publisher gets its own user with `ntfy access <user> <topic> write-only` and a token.
