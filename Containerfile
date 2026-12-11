FROM quay.io/fedora/fedora-bootc:45 AS rootfs

# Enable RPM Fusion Free and Nonfree repositories
RUN dnf -y install \
      https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
      https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm

# Swap ffmpeg-free for full ffmpeg, install multimedia codecs cleanly, and add intel-media-driver
RUN dnf -y swap ffmpeg-free ffmpeg --allowerasing && \
    dnf -y install @multimedia --setopt="install_weak_deps=False" --exclude=PackageKit-gstreamer-plugin && \
    dnf -y install intel-media-driver

# Install the Sway desktop group plus your requested packages
RUN dnf -y --skip-unavailable install \
      @sway-desktop-environment \
      aspell \
      aspell-de \
      aspell-en \
      aspell-fr \
      bat \
      brightnessctl \
      eza \
      fd \
      fish \
      foot \
      fzf \
      htop \
      i3status \
      jq \
      kitty \
      mpv \
      mutt \
      password-store \
      playerctl \
      ripgrep \
      rofi \
      stow \
      urlscan \
      w3m \
      yt-dlp \
      zathura \
      zathura-pdf-mupdf && \
    dnf clean all

# Copy system-wide configuration files into /etc
#COPY etc/ /etc/

# Validate bootc image rules before chunking
RUN bootc container lint

# Rechunk the rootfs into content-based layers for smaller future updates
FROM quay.io/coreos/chunkah:latest AS chunker
ARG CHUNKAH_CONFIG_STR
RUN --mount=from=rootfs,src=/,target=/rootfs \
    --mount=type=bind,target=/run/src,rw \
    chunkah build \
      --rootfs /rootfs \
      --config-str "${CHUNKAH_CONFIG_STR}" \
      --output oci:/run/src/out

FROM oci:out
