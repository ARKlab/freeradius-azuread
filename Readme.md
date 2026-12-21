# FreeRadius with AzureAD authentication

Docker image, tailored to be launched in Azure Container Instances, to provide a Radius server that authenticates users with Azure AD without and Domain Services using [freeradius-oauth2-perl](https://github.com/jimdigriz/freeradius-oauth2-perl).

## BREAKING: Move from DockerHub to Github Packages

Due to [`Free Team`](https://www.docker.com/blog/we-apologize-we-did-a-terrible-job-announcing-the-end-of-docker-free-teams/) tier being sunset by DockerHub, ARK is going to deprecate Docker image repositoy.

Update your deployments from `arkenergy/freeradius-azuread:latest` to `ghcr.io/arklab/freeradius-azuread:latest`.


# How to

1. Setup an Azure AD Application as illustrated in the [freeradius-oauth2-perl](https://github.com/jimdigriz/freeradius-oauth2-perl) project.
2. Spin up `ghcr.io/arklab/freeradius-azuread:latest` image with the following Env

| Env | Description | Example |
|--|--|--|
| AzureAdDomain | Your user domain used in the FreeRadius realm. | example.com |
| AzureAdClientId | The client ID obtained in step1 | 62a1f590-f324-4921-8412-fd7bbd8baa5a |
| AzureAdSecret | The Application secret from step1 | ***** |
| NASName | The name of the NAS Client, used in FreeRadius client.conf | PFSense |
| NASNetwork | The authorized network source for the NAS client. | 172.28.0.4/32 |
| NASSecret | The secret used by the NAS client to connect. | **** |

This is the sample command to use.

```
docker run -p 1812:1812/udp -p 1813:1813/udp -e AzureAdDomain='example.com' -e AzureAdClientId='$client_id' -e AzureAdSecret='$secret' -e NASName=$clientNAme -e NASNetwork=172.28.0.4/32 -e NASSecret=$nasSecret ghcr.io/arklab/freeradius-azuread:latest
```

The NAS must send the Message-Authenticator attribute in every Access-Request; since v1.3.0 (FreeRADIUS 3.2) requests without it are dropped with no reply, as protection against BlastRADIUS (CVE-2024-3596). In pfSense, leave **Disable Message Authenticator** unchecked in the RADIUS authentication server settings.

# Updates

| Tag | Content |
|--|--|
| `latest`, `v1`, `v1.2` | Newest release overall, of major 1, of minor 1.2. |
| `v1.2.0`, `v1.2.1`, ... | One image: the release (`.0`) or one of its weekly patches. It never changes. |
| `master` | Newest build of `master`, not released. |

Every week the newest release is rebuilt. If Alpine packages changed, a patch image (for example `v1.2.1`) is published automatically and `latest`, `v1` and `v1.2` move to it. Patch images are registry tags only: they have no git tag or GitHub release, and the package changes are listed in the summary of the workflow run. The image label `org.opencontainers.image.revision` names the release commit and `org.opencontainers.image.created` the build date. Only the newest release line gets these patches. FreeRADIUS itself comes from the official FreeRADIUS image, not from Alpine packages: its updates arrive as Renovate pull requests and ship with the next release.
A running container does not pull a new image by itself. Restart the Azure Container Instance, or `docker pull` the image and create a new container, to get the update.
GitHub turns off the weekly rebuild after 60 days without commits: if that happens, turn the `Docker` workflow on again in the Actions tab.

## Releasing (maintainers)

1. In a pull request, move the `[Unreleased]` entries of `CHANGELOG.md` to a new version heading, and merge it.
2. Create a GitHub release on `master` with a new tag `vX.Y.0` (or `vX.0.0`). The tag publishes the image. Other tags fail the build: patch numbers belong to the weekly rebuild.

The weekly run uses the workflow on `master` and the files of the newest release tag. It compares against the newest published image of that release and fails while that image is missing.
Any failed job can be re-run from the Actions tab: a release build re-run signs the image it already pushed. A weekly run that failed after publishing a patch is completed by the next weekly run, or by starting the workflow by hand.

# Security caveat

For this to work the NAS should use PAP authentication, meaning the clear-text password is received by the RADIUS server.
Adding that to the fact that this image doesn't support RADSEC TLS between NAS client and RADIUS server, means that the clear-text password is transferred unencryped between the NAS client and the RADIUS server.

**Do not use this image if the channel between the NAS and this RADIUS server is unsecure.**
