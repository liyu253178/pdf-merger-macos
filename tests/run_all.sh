#!/usr/bin/env bash
# PDF 工具箱 —— 一键回归测试。
#
# 四套测试各管一段，缺一不可：
#   1) --selftest         核心链路（界面/字体/拼版/图层/水印/打印），无界面即可跑
#   2) test_e2e.py        四条主链路的端到端断言 + 异常边界（真实文件，不打桩）
#   3) test_layers.py     图层列表 / 双击切换预览 / 打印目标优先级的交互行为
#   4) test_new_modules.py 去水印 / 页面管理 / 关闭退出的新增能力回归
#
# 用 offscreen 平台跑，无需真实显示器，CI 与本地一致。
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJ="$(dirname "$HERE")"
PY="${PY:-$PROJ/.venv-sys/bin/python}"

# 允许 `PY=python3 ./tests/run_all.sh`：先按命令名解析成绝对路径；
# 默认虚拟环境不存在时，再回退到系统 python3。
if [[ "$PY" != */* ]]; then
    PY="$(command -v "$PY" || true)"
fi
if [[ ! -x "$PY" ]]; then
    PY="$(command -v python3 || true)"
fi
if [[ ! -x "$PY" ]]; then
    echo "找不到 Python 解释器：$PY"
    echo "可用 PY=/path/to/python 覆盖。"
    exit 1
fi

export QT_QPA_PLATFORM=offscreen
# 断言里有中文文案（报错/进度/侧栏信息），把界面语言钉在中文，
# 否则测试结果会随运行机器的系统语言变化
export PDF_TOOLBOX_LANG=zh
cd "$PROJ"

status=0
run() {
    local title="$1"; shift
    echo
    echo "=============================================================="
    echo "  $title"
    echo "=============================================================="
    if "$@"; then
        echo "  → 通过"
    else
        echo "  → 失败"
        status=1
    fi
}

run "1/4 核心链路自检" "$PY" main.py --selftest
run "2/4 端到端功能测试" "$PY" "$HERE/test_e2e.py"
run "3/4 图层与预览交互测试" "$PY" "$HERE/test_layers.py"
run "4/4 去水印 / 页面管理 / 退出测试" "$PY" "$HERE/test_new_modules.py"

echo
if [[ "$status" -eq 0 ]]; then
    echo "ALL TESTS PASSED"
else
    echo "SOME TESTS FAILED"
fi
exit "$status"
