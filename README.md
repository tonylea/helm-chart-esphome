# ESPHome Helm Chart

![Downloads](https://img.shields.io/github/downloads/tonylea/helm-chart-esphome/total)

Deploys [ESPHome Device Builder](https://github.com/esphome/device-builder) from ESPHome's official image, [`ghcr.io/esphome/esphome`](https://github.com/esphome/esphome).

Devices are defined in the chart's values, so they can be kept in git.
A changed device reaches ESPHome within a couple of minutes, without a restart; adding or removing one restarts the pod.
A device saved in the web UI goes back to the version in the values when the pod restarts.

It runs one replica, and stops the old pod before starting the new one, since the config volume attaches to one node at a time.
Compilers and build files are on a volume that is deleted with the pod, so old compilers don't build up, and the first build after a restart downloads them again.

## Values

| Value | Default |
| --- | --- |
| `image.tag` | the chart's `appVersion` |
| `timezone` | `Europe/London` |
| `resources` | none |
| `devices` | none; each device's YAML, by file name without the extension |
| `existingSecret` | none; needed when a device uses `!secret` |
| `persistence.config.existingClaim` | none; the chart creates a claim |
| `persistence.config.storageClassName` | the cluster's default class |
| `persistence.config.size` | `100Mi` |
| `persistence.cache.storageClassName` | the cluster's default class |
| `persistence.cache.size` | `8Gi` |
| `httpRoute.enabled` | `false` |
| `httpRoute.parentRefs` | none; required when enabled |
| `httpRoute.hostnames` | none |

## Requirements

- A storage class for both volumes, the cluster's default unless named.
  Block storage suits them better than a network share such as NFS, which is slow with the compilers' many small files.
- A Secret with a `secrets.yaml` key, when a device uses `!secret`.
- Devices with a fixed IP address, set with `manual_ip` or `use_address`, since a pod can't look up their `.local` names.
- The Gateway API's `HTTPRoute` CRD, when `httpRoute.enabled` is set.

## Usage

```sh
helm repo add esphome https://tonylea.github.io/helm-chart-esphome
helm install esphome esphome/esphome --values my-values.yaml
```

```yaml
existingSecret: esphome
devices:
  kitchen: |
    esphome:
      name: kitchen
    esp32:
      variant: esp32
    wifi:
      ssid: !secret wifi_ssid
      password: !secret wifi_password
      use_address: 192.0.2.10
```

`helm test esphome` asks ESPHome to load and check every device.

## Development

Pull requests run:

- `helm lint --strict`, and the rendered chart checked by kubeconform against Kubernetes 1.37.
- helm-unittest's tests in `tests/`.
- An install with chart-testing in a kind cluster, with the Secret from `ci/kind`.

Commits follow Conventional Commits.
Releases are versioned and tagged automatically from `main`, and published to the Helm repository on this repo's GitHub Pages.
