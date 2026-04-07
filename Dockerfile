# ============================================================
# malcove - lightweight malware analysis container
# Ubuntu 24.04 base — provisioned via Ansible
# ============================================================
FROM kasmweb/core-ubuntu-noble:1.18.0

LABEL maintainer="Tanner Filip"
LABEL description="Malcove - lightweight malware analysis environment"

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC
USER root

# YARA Forge tier: core | extended | full
ARG YARAFORGE_TIER=extended
ENV YARAFORGE_TIER=${YARAFORGE_TIER}

# Bootstrap: Python + Ansible + git
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 python3-pip ansible git

# Ensure we get the latest commit - https://stackoverflow.com/questions/35134713/disable-cache-for-specific-run-commands
ADD "https://api.github.com/repos/tannerfilip/malcove-ansible/commits?per_page=1" latest_commit 
RUN git clone https://github.com/TannerFilip/malcove-ansible /opt/malcove


WORKDIR /opt/malcove
RUN ansible-galaxy install -r requirements.yml
RUN ansible-playbook playbooks/provision_malbox.yml \
    -e malbox_yara_forge_tier=${YARAFORGE_TIER} \
    -c local \
    && rm -rf /root/.cache /tmp/*

RUN mkdir -p /analysis/samples /analysis/output

WORKDIR /analysis

CMD ["/bin/bash"]