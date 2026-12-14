# OnePlus 13 Factory Attestation Identity

一个极小的 KernelSU 属性模块，用于解决国版 OnePlus 13（PJZ110）刷国际版 ColorOS（CPH2653）后，StrongBox 设备属性认证返回 `CANNOT_ATTEST_IDS (-66)` 的问题。

## 问题原因

国版 OnePlus 13 的 StrongBox 安全芯片保存的是出厂硬件身份：

| 字段 | 出厂国版身份 |
| --- | --- |
| Brand | `OnePlus` |
| Device | `OP5D0DL1` |
| Product | `PJZ110` |
| Manufacturer | `OnePlus` |
| Model | `PJZ110` |

刷入国际版系统后，Android 默认向 StrongBox 请求国际版身份（例如 `OP5D55L1 / CPH2653EEA / CPH2653`）。设备 ID 已存储且 provisioning 已锁定，StrongBox 无法改写成国际版身份，因此请求不匹配并返回 `-66`。

Android 为此提供了标准的 `*_for_attestation` 属性。该模块只在 Zygote 启动前把这些属性设置为设备实际拥有的出厂身份：

```properties
ro.product.brand_for_attestation=OnePlus
ro.product.device_for_attestation=OP5D0DL1
ro.product.name_for_attestation=PJZ110
ro.product.manufacturer_for_attestation=OnePlus
ro.product.model_for_attestation=PJZ110
```

普通的 `ro.product.device`、`ro.product.name`、`ro.product.model` 不会被修改，系统仍显示为国际版 CPH2653。

模块不 Hook KeyMint、KeyStore、StrongBox 或系统框架，也不生成或伪造证书。

## 适用环境

- OnePlus 13 国版 PJZ110 硬件
- 刷入国际版 CPH2653 ColorOS 后出现的 StrongBox 设备属性不匹配
- 已解锁并安装 KernelSU
- `resetprop` 位于 `/data/adb/ksu/bin/resetprop`

已在以下环境验证：

- `CPH2653_17.0.1.202(EX01)`，Android 17
- KernelSU
- StrongBox applet `3.0.14.1`

不要在非 OnePlus 13 或非 PJZ110 硬件上安装。

## 安装

从 Release 下载模块 ZIP，在 KernelSU 中安装并重启。

重启后检查：

```sh
getprop ro.product.device_for_attestation
getprop ro.product.name_for_attestation
getprop ro.product.model_for_attestation
```

预期输出：

```text
OP5D0DL1
PJZ110
PJZ110
```

系统主型号应保持国际版：

```sh
getprop ro.product.device
getprop ro.product.name
getprop ro.product.model
```

## TEE ID 对齐

StrongBox 使用出厂国版身份后，TEE 中保存的设备 ID 也必须相同，否则 TEE ID 认证会与新属性不匹配。

如果 TEE ID 已被写成国际版值，需要对 TEE 重新执行一次 RKP 模式的 ID 下发。TEE ID 会写入安全存储，之后不需要重复执行。

本仓库不包含 OPPO/Qualcomm 的 `KmInstallKeybox` 二进制。请从自己设备的官方固件 `vendor.img` 中提取原版工具，然后使用 `scripts/patch-kminstallkeybox.py` 生成仅读取独立临时属性的副本：

```sh
python3 scripts/patch-kminstallkeybox.py \
  /path/to/KmInstallKeybox \
  /path/to/KmInstallKeybox-cnprops
```

将补丁后的文件放入手机：

```sh
adb push /path/to/KmInstallKeybox-cnprops /data/local/tmp/
adb shell su -c "chmod 755 /data/local/tmp/KmInstallKeybox-cnprops"
```

在手机 root shell 中执行：

```sh
sh /data/local/tmp/provision_tee_cn_ids.sh /data/local/tmp/KmInstallKeybox-cnprops
```

该脚本会暂时设置独立的 `ro.rkp.cn.*_` 属性，执行 ID 下发，然后恢复并清理临时属性。它不会改系统主型号。

## 验证

### 工程模式

打开 `*#899#` → 手动测试 → 其他 → Attestation 全量功能测试，三项应全部通过：

```text
Attestation Key Device Modify : Pass
Attestation Key ID Modify : Pass
StrongBox Attestation Key ID Modify : Pass
```

### Key Attestation

在 Key Attestation 中启用：

- 使用安全模块
- 认证设备型号
- 使用认证密钥（可选）
- 认证 RSA 密钥（可选）

生成 StrongBox 证书后，证书应包含：

```text
brand=OnePlus
device=OP5D0DL1
product=PJZ110
manufacturer=OnePlus
model=PJZ110
```

## 卸载

移除模块并重启会撤销开机属性。已经写入安全存储的 TEE ID 不会自动恢复；如果以后不需要这套对齐方案，应重新把 TEE ID 写回当前系统身份。

## 构建

```sh
./build.sh
```

生成的 ZIP 可直接用于 KernelSU 安装。

## License

MIT
