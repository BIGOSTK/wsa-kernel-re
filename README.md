# wsa-kernel-re

给 WSA-Next 的 Android 15 内核加逆向分析能力的 GitHub Actions 构建。

## 产物

- `kernel`：x86_64 bzImage（PE 结构，可直接替换 `C:\Program Files\WSA-Next\Tools\kernel`）
- `wsa-kernel.config`：本次构建的最终配置
- `Module.symvers`：将来自编 `.ko` 需要它（内核开了 MODVERSIONS）
- `System.map`

## 相对原厂内核的改动

只加分析能力，不动 WSA 运行时依赖：

- `CONFIG_UPROBES` / `CONFIG_UPROBE_EVENTS`：原厂内核里编了但实测 enable 失败，这里连同事件层重编
- `CONFIG_DEBUG_INFO` + `DEBUG_INFO_BTF`：bpftrace、CO-RE、结构体自省
- `KPROBE_EVENTS_ON_NOTRACE`、`FTRACE_SYSCALLS`、`FUNCTION_GRAPH_TRACER`、`KALLSYMS_ALL`
- 保持 `MODULE_SIG` 关闭、`MODVERSIONS` 开启

## 复现方式

工作流 `build-kernel.yml`：

1. 装 clang 21（apt.llvm.org）、pahole 1.30（BTF 需要 >= 1.29）
2. 拉 `microsoft/WSL2-Linux-Kernel` 的 `linux-msft-wsl-6.18.y`
3. 从 AOSP `kernel/common android15-6.6` 取 ashmem / xt_quota2 / uid_sys_stats / xt_IDLETIMER
4. 跑 WSA-Next 的 `port-ack.py`、`fix-ack-618.py` 打 ACK 补丁
5. 用 `configs/wsa-running.config`（从在跑的内核导出的实跑配置）+ RE 增量配置编译
6. 校验关键符号没有被 olddefconfig 掉，再编 `bzImage`

## 部署（本机）

```powershell
# 备份
Copy-Item "C:\Program Files\WSA-Next\Tools\kernel" "C:\Program Files\WSA-Next\Tools\kernel.bak" -Force
# 替换（管理员）
Copy-Item .\kernel "C:\Program Files\WSA-Next\Tools\kernel" -Force
# 重启 Android
& "C:\Program Files\WSA-Next\WSA-Next.exe" stop
& "C:\Program Files\WSA-Next\WSA-Next.exe" launch
```

出问题就把 `kernel.bak` 改回 `kernel` 再启动。
