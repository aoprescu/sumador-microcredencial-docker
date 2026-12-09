FROM debian:bookworm

WORKDIR /core

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates git build-essential autoconf gperf flex bison \
        zlib1g-dev python3.11 python3.11-venv libpython3.11 \
    && rm -rf /var/lib/apt/lists/*

ARG IVERILOG_VERSION=12_0
RUN git clone https://github.com/steveicarus/iverilog.git && \
    cd iverilog && git checkout v${IVERILOG_VERSION} && \
    autoconf && ./configure && make -j$(nproc) && make install && \
    cd /core && rm -rf iverilog

RUN python3.11 -m venv /core/venv
ENV PATH="/core/venv/bin:$PATH"

ARG COCOTB_VERSION=2.0.1
ARG NUMPY_VERSION=2.2.3
ARG BITSTRING_VERSION=4.3.0
ARG FUSESOC_VERSION=2.4.5
RUN pip install --no-cache-dir cocotb==${COCOTB_VERSION} numpy==${NUMPY_VERSION} \
        bitstring==${BITSTRING_VERSION} fusesoc==${FUSESOC_VERSION} pytest

RUN fusesoc library add fusesoc_cores https://github.com/fusesoc/fusesoc-cores
RUN fusesoc library add fusesoc_cores_gcq https://github.com/germancq/fusesoc_cores_library

RUN mkdir /core/shared && fusesoc library add /core/shared/

CMD ["bash"]
