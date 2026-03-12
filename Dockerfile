FROM ollama-openclaw:v0.1
SHELL ["/bin/bash", "-c"]

EXPOSE 11434
EXPOSE 18789

RUN apt-get update && apt-get upgrade -y
RUN apt-get install -y curl zstd git build-essential sudo python3 python3-pip python-is-python3 python3.12-venv uvicorn
RUN /usr/bin/curl -fsSL https://ollama.com/install.sh | sh

RUN useradd -s /bin/bash -m -G sudo ollama
RUN echo "ollama ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers
USER ollama
WORKDIR /home/ollama

ENV OLLAMA_FLASH_ATTENTION=1
ENV OLLAMA_GPU_OVERHEAD=1073741824
ENV OLLAMA_KV_CACHE_TYPE=q8_0
ENV OLLAMA_NEW_ENGINE=true
ENV OLLAMA_HOST=0.0.0.0
ENV OLLAMA_NO_CLOUD=true

ENV NVARCH=x86_64
ENV LD_LIBRARY_PATH=/usr/local/nvidia/lib:/usr/local/nvidia/lib64:/usr/local/cuda/lib64
ENV NVIDIA_VISIBLE_DEVICES=all
ENV NV_LIBNPP_PACKAGE=libnpp-13-1=13.0.3.3-1
ENV NV_LIBCUBLAS_PACKAGE_NAME=libcublas-13-1
ENV NV_CUDNN_PACKAGE=libcudnn9-cuda-13=9.17.1.4-1
ENV PATH=/usr/local/nvidia/bin:/usr/local/cuda/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/home/linuxbrew/.linuxbrew/bin
ENV NVIDIA_REQUIRE_CUDA="cuda>=13.1 brand=unknown,driver>=535,driver<536 brand=grid,driver>=535,driver<536 brand=tesla,driver>=535,driver<536 brand=nvidia,driver>=535,driver<536 brand=quadro,driver>=535,driver<536 brand=quadrortx,driver>=535,driver<536 brand=nvidiartx,driver>=535,driver<536 brand=vapps,driver>=535,driver<536 brand=vpc,driver>=535,driver<536 brand=vcs,driver>=535,driver<536 brand=vws,driver>=535,driver<536 brand=cloudgaming,driver>=535,driver<536 brand=unknown,driver>=550,driver<551 brand=grid,driver>=550,driver<551 brand=tesla,driver>=550,driver<551 brand=nvidia,driver>=550,driver<551 brand=quadro,driver>=550,driver<551 brand=quadrortx,driver>=550,driver<551 brand=nvidiartx,driver>=550,driver<551 brand=vapps,driver>=550,driver<551 brand=vpc,driver>=550,driver<551 brand=vcs,driver>=550,driver<551 brand=vws,driver>=550,driver<551 brand=cloudgaming,driver>=550,driver<551 brand=unknown,driver>=570,driver<571 brand=grid,driver>=570,driver<571 brand=tesla,driver>=570,driver<571 brand=nvidia,driver>=570,driver<571 brand=quadro,driver>=570,driver<571 brand=quadrortx,driver>=570,driver<571 brand=nvidiartx,driver>=570,driver<571 brand=vapps,driver>=570,driver<571 brand=vpc,driver>=570,driver<571 brand=vcs,driver>=570,driver<571 brand=vws,driver>=570,driver<571 brand=cloudgaming,driver>=570,driver<571 brand=unknown,driver>=575,driver<576 brand=grid,driver>=575,driver<576 brand=tesla,driver>=575,driver<576 brand=nvidia,driver>=575,driver<576 brand=quadro,driver>=575,driver<576 brand=quadrortx,driver>=575,driver<576 brand=nvidiartx,driver>=575,driver<576 brand=vapps,driver>=575,driver<576 brand=vpc,driver>=575,driver<576 brand=vcs,driver>=575,driver<576 brand=vws,driver>=575,driver<576 brand=cloudgaming,driver>=575,driver<576 brand=unknown,driver>=580,driver<581 brand=grid,driver>=580,driver<581 brand=tesla,driver>=580,driver<581 brand=nvidia,driver>=580,driver<581 brand=quadro,driver>=580,driver<581 brand=quadrortx,driver>=580,driver<581 brand=nvidiartx,driver>=580,driver<581 brand=vapps,driver>=580,driver<581 brand=vpc,driver>=580,driver<581 brand=vcs,driver>=580,driver<581 brand=vws,driver>=580,driver<581 brand=cloudgaming,driver>=580,driver<581"
ENV NVIDIA_DRIVER_CAPABILITIES=compute,utility
ENV NV_LIBCUBLAS_PACKAGE=libcublas-13-1=13.2.1.1-1
ENV NV_CUDNN_VERSION=9.17.1.4-1
ENV NV_CUDA_CUDART_VERSION=13.1.80-1
ENV CUDA_VERSION=13.1.1
ENV NV_CUDA_LIB_VERSION=13.1.1-1
ENV NV_LIBCUSPARSE_VERSION=12.7.3.1-1
ENV NV_LIBCUBLAS_VERSION=13.2.1.1-1
ENV NV_NVTX_VERSION=13.1.115-1
ENV NV_LIBNPP_VERSION=13.0.3.3-1
ENV NVIDIA_PRODUCT_NAME=CUDA
ENV NV_CUDNN_PACKAGE_NAME=libcudnn9-cuda-13

RUN /usr/bin/curl -o- https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh | bash
RUN eval $(/home/linuxbrew/.linuxbrew/bin/brew shellenv)
RUN /home/linuxbrew/.linuxbrew/bin/brew install gcc
RUN /home/linuxbrew/.linuxbrew/bin/brew install node@24
RUN /usr/bin/curl -fsSL https://openclaw.ai/install.sh | bash -s -- --no-prompt --no-onboard

RUN ollama serve & server=$! ; \
    sleep 5 ; \
    ollama pull glm-4.7-flash:latest ; \
    kill $server

RUN mkdir /home/ollama/.openclaw && chown ollama:ollama /home/ollama/.openclaw
COPY --chmod=600 --chown=ollama:ollama openclaw.json /home/ollama/.openclaw/openclaw.json
COPY --chmod=600 --chown=ollama:ollama .env /home/ollama/.openclaw/.env
RUN ls -la /home/ollama/.openclaw/
RUN openclaw gateway --allow-unconfigured & gw=$! ; \
    openclaw onboard --non-interactive --accept-risk \
    --mode local --auth-choice skip --gateway-auth token \
    --skip-skills ; \
    kill $gw
RUN ln -s /home/linuxbrew/.linuxbrew/lib/node_modules/openclaw/skills /home/ollama/.openclaw/skills

CMD ollama serve & sleep 5 && openclaw gateway run --bind lan & sleep 5 && openclaw tui
