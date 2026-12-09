# Workspace de la microcredencial, ordenado para aprovechar la caché:
# arriba lo que más tarda y menos cambia, abajo lo que más cambia.
FROM debian:bookworm

WORKDIR /core

# 1. Paquetes del sistema: update e install en el mismo RUN, y limpieza al final
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates git build-essential make autoconf gperf \
        flex bison libfl-dev help2man perl \
        python3.11 python3.11-venv python3-dev \
        cmake clang lld gawk pkg-config tcl-dev libreadline-dev \
        libffi-dev zlib1g-dev libboost-all-dev libeigen3-dev \
        openfpgaloader graphviz xdot neovim \
    && rm -rf /var/lib/apt/lists/*

# 2. Icarus Verilog: clonar, compilar, instalar y borrar el código en un solo RUN
ARG IVERILOG_VERSION=12_0
RUN git clone --depth 1 --branch v${IVERILOG_VERSION} \
        https://github.com/steveicarus/iverilog.git && \
    cd iverilog && autoconf && ./configure && \
    make -j$(nproc) && make install && \
    cd /core && rm -rf iverilog

# 3. Verilator
ARG VERILATOR_VERSION=5.032
RUN git clone --depth 1 --branch v${VERILATOR_VERSION} \
        https://github.com/verilator/verilator.git && \
    cd verilator && autoconf && ./configure && \
    make -j$(nproc) && make install && \
    cd /core && rm -rf verilator

# 4. Yosys (síntesis)
ARG YOSYS_VERSION=0.61
RUN git clone --depth 1 --recurse-submodules --shallow-submodules \
        --branch v${YOSYS_VERSION} https://github.com/YosysHQ/yosys.git && \
    cd yosys && make -j$(nproc) && make install && \
    cd /core && rm -rf yosys

# 5. venv en el PATH: a partir de aquí python y pip son los del venv
RUN python3.11 -m venv /core/venv
ENV VIRTUAL_ENV=/core/venv
ENV PATH="/core/venv/bin:$PATH"

# 6. Apycula: nextpnr lo necesita para compilar el soporte de Gowin
ARG APYCULA_VERSION=0.29
RUN pip install --no-cache-dir apycula==${APYCULA_VERSION}

# 7. nextpnr (place & route), solo para FPGAs Gowin
ARG NEXTPNR_VERSION=nextpnr-0.9
RUN git clone --depth 1 --recurse-submodules --shallow-submodules \
        --branch ${NEXTPNR_VERSION} https://github.com/YosysHQ/nextpnr.git && \
    cd nextpnr && mkdir build && cd build && \
    cmake .. -DARCH="himbaechel" -DHIMBAECHEL_UARCH="gowin" && \
    make -j$(nproc) && make install && \
    cd /core && rm -rf nextpnr

# 8. Paquetes de Python para verificar: lo que más cambia, casi al final
ARG COCOTB_VERSION=2.0.1
ARG BITSTRING_VERSION=4.3.0
ARG NUMPY_VERSION=2.2.3
ARG FUSESOC_VERSION=2.4.5
RUN pip install --no-cache-dir \
        cocotb==${COCOTB_VERSION} \
        bitstring==${BITSTRING_VERSION} \
        numpy==${NUMPY_VERSION} \
        fusesoc==${FUSESOC_VERSION} \
        pytest

# 9. Librerías de FuseSoC (fusesoc.conf queda en /core)
RUN fusesoc library add fusesoc_cores https://github.com/fusesoc/fusesoc-cores && \
    fusesoc library add fusesoc_cores_gcq https://github.com/germancq/fusesoc_cores_library && \
    mkdir /core/shared && \
    fusesoc library add shared /core/shared/

CMD ["bash"]
