from __future__ import annotations

import csv
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt


ROOT = Path(__file__).resolve().parents[1]
METRICS = ROOT / "analysis" / "metrics"
FIGURES = ROOT / "figures"
METRICS.mkdir(parents=True, exist_ok=True)
FIGURES.mkdir(parents=True, exist_ok=True)


def write_csv(name: str, fieldnames: list[str], rows: list[dict[str, object]]) -> None:
    with (METRICS / name).open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)


def save(fig: plt.Figure, name: str) -> None:
    fig.savefig(FIGURES / name, dpi=180, bbox_inches="tight")
    plt.close(fig)


density_rows = [
    {"sparsity": 0.0, "density": 1.0, "int4_w": 0.4042, "int4_vsq_w": 0.4251, "int8_w": 0.5060},
    {"sparsity": 0.3, "density": 0.7, "int4_w": 0.3844, "int4_vsq_w": 0.4060, "int8_w": 0.4570},
    {"sparsity": 0.5, "density": 0.5, "int4_w": 0.3703, "int4_vsq_w": 0.3896, "int8_w": 0.4108},
    {"sparsity": 0.7, "density": 0.3, "int4_w": 0.3548, "int4_vsq_w": 0.3716, "int8_w": 0.3635},
    {"sparsity": 0.9, "density": 0.1, "int4_w": 0.3325, "int4_vsq_w": 0.3475, "int8_w": 0.3188},
    {"sparsity": 1.0, "density": 0.0, "int4_w": 0.3141, "int4_vsq_w": 0.3136, "int8_w": 0.2982},
]
write_csv(
    "power_vs_density.csv",
    ["sparsity", "density", "int4_w", "int4_vsq_w", "int8_w"],
    density_rows,
)

density_plot = list(reversed(density_rows))
fig, ax = plt.subplots(figsize=(7.2, 4.5))
x = [row["density"] for row in density_plot]
ax.plot(x, [row["int4_w"] for row in density_plot], marker="o", label="INT4")
ax.plot(x, [row["int4_vsq_w"] for row in density_plot], marker="o", label="INT4_VSQ")
ax.plot(x, [row["int8_w"] for row in density_plot], marker="o", label="INT8")
ax.set_title("Reported power versus density")
ax.set_xlabel("Density")
ax.set_ylabel("Power (W)")
ax.set_xticks(x)
ax.grid(True, alpha=0.25)
ax.legend()
save(fig, "power_vs_density.png")


area_rows = [
    {"source": "synthesis", "metric": "u_acc", "value": 342114.3646, "unit": "um^2", "definition": "hierarchy area"},
    {"source": "synthesis", "metric": "u_buffer", "value": 2331526.5582, "unit": "um^2", "definition": "hierarchy area"},
    {"source": "synthesis", "metric": "u_mac", "value": 3946556.8420, "unit": "um^2", "definition": "hierarchy area"},
    {"source": "synthesis", "metric": "u_ppu", "value": 891651.0098, "unit": "um^2", "definition": "hierarchy area"},
    {"source": "synthesis", "metric": "u_softmax", "value": 1299874.0143, "unit": "um^2", "definition": "hierarchy area"},
    {"source": "synthesis", "metric": "residual", "value": 6054.625877, "unit": "um^2", "definition": "reported total minus hierarchy sum"},
    {"source": "synthesis", "metric": "reported_total_cell_area", "value": 8817777.414777, "unit": "um^2", "definition": "core_syn.area"},
    {"source": "apr", "metric": "u_acc", "value": 350971.3980, "unit": "um^2", "definition": "APR hierarchy area"},
    {"source": "apr", "metric": "u_buffer", "value": 2316249.9738, "unit": "um^2", "definition": "APR hierarchy area"},
    {"source": "apr", "metric": "u_mac", "value": 3188229.8148, "unit": "um^2", "definition": "APR hierarchy area"},
    {"source": "apr", "metric": "u_ppu", "value": 768604.7862, "unit": "um^2", "definition": "APR hierarchy area"},
    {"source": "apr", "metric": "u_softmax", "value": 1042855.4016, "unit": "um^2", "definition": "APR hierarchy area"},
    {"source": "apr", "metric": "core_area", "value": 11023553.8224, "unit": "um^2", "definition": "analyzeFP.rpt"},
    {"source": "apr", "metric": "chip_area", "value": 12114395.8536, "unit": "um^2", "definition": "analyzeFP.rpt"},
]
write_csv("area_breakdown.csv", ["source", "metric", "value", "unit", "definition"], area_rows)

synthesis_modules = [
    ("u_acc", 342114.3646),
    ("u_buffer", 2331526.5582),
    ("u_mac", 3946556.8420),
    ("u_ppu", 891651.0098),
    ("u_softmax", 1299874.0143),
    ("residual", 6054.625877),
]
fig, ax = plt.subplots(figsize=(7.2, 4.5))
ax.bar([name for name, _ in synthesis_modules], [value / 1e6 for _, value in synthesis_modules], color="#4472C4")
ax.set_title("Synthesis hierarchy area")
ax.set_ylabel("Area (million um^2)")
ax.set_xlabel("Module / residual")
ax.grid(axis="y", alpha=0.25)
save(fig, "area_breakdown.png")


power_breakdown_rows = [
    {"component": "internal", "value_w": 0.3164, "source": "Power_analysis.py"},
    {"component": "switching", "value_w": 0.0665, "source": "Power_analysis.py"},
    {"component": "leakage", "value_w": 0.0066, "source": "Power_analysis.py"},
    {"component": "rounding_residual", "value_w": 0.0001, "source": "0.3896 - displayed components"},
]
write_csv("power_breakdown.csv", ["component", "value_w", "source"], power_breakdown_rows)

fig, ax = plt.subplots(figsize=(6.5, 4.2))
labels = [row["component"] for row in power_breakdown_rows]
values = [row["value_w"] for row in power_breakdown_rows]
ax.bar(labels, values, color=["#70AD47", "#ED7D31", "#A5A5A5", "#D9D9D9"])
ax.set_title("Reported power composition (total 0.3896 W)")
ax.set_ylabel("Power (W)")
ax.tick_params(axis="x", rotation=20)
ax.grid(axis="y", alpha=0.25)
save(fig, "power_breakdown.png")


functional_rows = [
    {
        "mode": "INT4",
        "log": "06_POST/run_06_int4.log",
        "clock_period_ns": 6.25,
        "frequency_mhz": 160.0,
        "mac_cycles": 4103,
        "simulation_time_ps": 26739063,
        "softmax_errors": 7,
        "reference_nonzero": 4289,
        "error_rate_percent": 0.1632,
        "large_errors_ge_2": 4,
        "large_error_limit": "",
        "notes": "compile errors 0; 8389 warnings",
    },
    {
        "mode": "INT4_VSQ",
        "log": "06_POST/run_06_int4_vsq.log",
        "clock_period_ns": 6.25,
        "frequency_mhz": 160.0,
        "mac_cycles": 4103,
        "simulation_time_ps": 26739063,
        "softmax_errors": 12,
        "reference_nonzero": 4766,
        "error_rate_percent": 0.2518,
        "large_errors_ge_2": 9,
        "large_error_limit": "",
        "notes": "compile errors 0; 8389 warnings",
    },
    {
        "mode": "INT8",
        "log": "06_POST/run_06_int8.log",
        "clock_period_ns": 6.25,
        "frequency_mhz": 160.0,
        "mac_cycles": 8199,
        "simulation_time_ps": 52339063,
        "softmax_errors": 23,
        "reference_nonzero": "",
        "error_rate_percent": 0.4681,
        "large_errors_ge_2": 12,
        "large_error_limit": 20,
        "notes": "compile errors 0; 8389 warnings; source log message conflicts with numeric 0.5% threshold",
    },
]
write_csv(
    "functional_results.csv",
    [
        "mode", "log", "clock_period_ns", "frequency_mhz", "mac_cycles",
        "simulation_time_ps", "softmax_errors", "reference_nonzero",
        "error_rate_percent", "large_errors_ge_2", "large_error_limit", "notes",
    ],
    functional_rows,
)

fig, ax = plt.subplots(figsize=(6.5, 4.2))
ax.bar([row["mode"] for row in functional_rows], [row["error_rate_percent"] for row in functional_rows], color="#C00000")
ax.axhline(0.5, color="#404040", linestyle="--", linewidth=1, label="0.5% reference")
ax.set_title("Post-layout softmax numeric error rate")
ax.set_ylabel("Error rate (%)")
ax.grid(axis="y", alpha=0.25)
ax.legend()
save(fig, "functional_error_rates.png")


stage_names = ["MAC", "scale", "bias", "truncate", "quantize", "softmax"]
stage_cycles = {
    "INT4": [4103, 1, 2, 3, 87, 152],
    "INT4_VSQ": [4103, 1, 2, 3, 87, 152],
    "INT8": [8199, 1, 2, 3, 87, 152],
}
stage_rows = []
for mode, cycles in stage_cycles.items():
    for stage, cycles_value in zip(stage_names, cycles):
        stage_rows.append(
            {
                "mode": mode,
                "stage": stage,
                "clock_period_ns": 6.25,
                "frequency_mhz": 160.0,
                "cycles": cycles_value,
                "duration_ns": cycles_value * 6.25,
            }
        )
write_csv(
    "stage_cycles.csv",
    ["mode", "stage", "clock_period_ns", "frequency_mhz", "cycles", "duration_ns"],
    stage_rows,
)

fig, ax = plt.subplots(figsize=(8.0, 4.8))
positions = list(range(len(stage_names)))
width = 0.24
offsets = {"INT4": -width, "INT4_VSQ": 0.0, "INT8": width}
colors = {"INT4": "#5B9BD5", "INT4_VSQ": "#ED7D31", "INT8": "#70AD47"}
for mode in stage_cycles:
    ax.bar(
        [position + offsets[mode] for position in positions],
        stage_cycles[mode],
        width=width,
        label=mode,
        color=colors[mode],
    )
ax.set_title("Clock 6.25 ns (160 MHz) and stage cycles")
ax.set_ylabel("Cycles")
ax.set_xticks(positions)
ax.set_xticklabels(stage_names)
ax.set_yscale("log")
ax.grid(axis="y", alpha=0.25)
ax.legend()
save(fig, "clock_rate_stage_cycles.png")

