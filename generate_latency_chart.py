import matplotlib.pyplot as plt
import seaborn as sns
import numpy as np
import os

# Create directory if it doesn't exist
output_dir = r"c:\Users\VIGNESH\Downloads\flood-main\smfm img"
os.makedirs(output_dir, exist_ok=True)

# Data for the graph
labels = ['Standard Load\n(Normal Operations)', 'Peak Simulated Load\n(500 Concurrent Submissions)']
latency_values = [1.4, 1.9]

# Define plot style
sns.set_theme(style="whitegrid")
plt.figure(figsize=(9, 6))

# Define colors based on target condition
# Standard load is below 1.5 (Green), Peak load is slightly above (Orange)
colors = ['#2ca02c', '#ff7f0e']

# Create barplot
bars = sns.barplot(x=labels, y=latency_values, palette=colors)

# Add the Target NFR1 Line
target_line = 1.5
plt.axhline(y=target_line, color='red', linestyle='--', linewidth=2.5, label=f'NFR1 Target Latency ({target_line}s)')

# Add value text on top of the bars
for i, bar in enumerate(bars.patches):
    plt.text(
        bar.get_x() + bar.get_width() / 2, 
        bar.get_height() + 0.05, 
        f'{latency_values[i]} sec', 
        ha='center', 
        va='bottom', 
        fontsize=12, 
        fontweight='bold',
        color='black'
    )

# Formatting the graph
plt.title('Fig 12.4: System Latency Benchmark\nTicket Submission to Rescue Map Render', fontsize=14, fontweight='bold', pad=20)
plt.ylabel('Latency (Seconds)', fontsize=12, fontweight='bold')
plt.ylim(0, 2.5) # Expand y-axis to make room for text

# Legend and clean up
plt.legend(loc='upper left', fontsize=11, frameon=True, shadow=True)
plt.tight_layout()

# Save the figure
output_path = os.path.join(output_dir, "11_Latency_Benchmark_Graph.png")
plt.savefig(output_path, dpi=300, bbox_inches='tight')

print(f"Graph generated successfully at: {output_path}")
