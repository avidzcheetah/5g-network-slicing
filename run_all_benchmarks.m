%% 5G Network Slicing Automated Benchmarking & Evaluation Suite
%  File: run_all_benchmarks.m

clear; clc; close all;

% 1. Add paths to sub-folders to allow seamless execution
addpath('src');
addpath('scenarios');

fprintf('============================================================\n');
fprintf('   5G NR SLICING & RESOURCE ALLOCATION BENCHMARKING ENGINE  \n');
fprintf('============================================================\n\n');

% 2. System-wide Constants Configuration
simTime      = 100;                 
carrier      = nrCarrierConfig;
carrier.SubcarrierSpacing = 30; 
carrier.CyclicPrefix = 'normal';
slotDuration = 0.5e-3; 
gnobPosition = [0, 0, 10];      
totalRBs     = 51; 

% Create automated output directory path
outputDir = 'results';
if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

%% 3. Execute Benchmarking Scenarios Pipeline
% Running Scenario 1
[tx_nom, lat_nom, ~] = sim_nominal_load(simTime, carrier, slotDuration, gnobPosition, totalRBs);

% Running Scenario 2
[tx_cong, lat_cong, ~] = sim_embb_congestion(simTime, carrier, slotDuration, gnobPosition, totalRBs);

% Running Scenario 3
[tx_crit, lat_crit, ~] = sim_urllc_critical(simTime, carrier, slotDuration, gnobPosition, totalRBs);

%% 4. Data Processing & Metric Extraction
timeAxisMs = (1:simTime) * (slotDuration * 1000);

% Aggregate Throughput Calculations (kbps per slot conversion)
embb_nom_tp  = sum(tx_nom(1:2, :), 1) ./ 1e3;
urllc_nom_tp = sum(tx_nom(3:4, :), 1) ./ 1e3;

embb_cong_tp  = sum(tx_cong(1:2, :), 1) ./ 1e3;
urllc_cong_tp = sum(tx_cong(3:4, :), 1) ./ 1e3;

embb_crit_tp  = sum(tx_crit(1:2, :), 1) ./ 1e3;
urllc_crit_tp = sum(tx_crit(3:4, :), 1) ./ 1e3;

% Average Latency Groupings
avgLatencies = [
    mean(mean(lat_nom(1:2, :))),  mean(mean(lat_nom(3:4, :)));   % Nominal
    mean(mean(lat_cong(1:2, :))), mean(mean(lat_cong(3:4, :)));  % eMBB Congestion
    mean(mean(lat_crit(1:2, :))), mean(mean(lat_crit(3:4, :)))   % uRLLC Edge-Drop
];

%% 5. Automated Data Plotting and Visualization Factory
fprintf('\nGenerating high-performance diagnostic visualization windows...\n');
hFig = figure('Name', 'System Performance Metrics Comparison Dashboard', 'Color', 'w', 'Position', [100, 100, 1100, 850]);

% --- Subplot 1: Throughput Analysis Matrix ---
subplot(2,1,1);
plot(timeAxisMs, embb_nom_tp, 'b-', 'LineWidth', 1.5); hold on;
plot(timeAxisMs, urllc_nom_tp, 'r-', 'LineWidth', 1.5);
plot(timeAxisMs, embb_cong_tp, 'b--', 'LineWidth', 2);
plot(timeAxisMs, urllc_cong_tp, 'r--', 'LineWidth', 2);
plot(timeAxisMs, embb_crit_tp, 'b:', 'LineWidth', 2);
plot(timeAxisMs, urllc_crit_tp, 'r:', 'LineWidth', 2);
grid on;
title('Throughput Performance Comparison across Stress Scenarios', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Simulation Timeline (ms)'); ylabel('Aggregate Throughput (kbps / slot)');
legend({'eMBB (Nominal)', 'uRLLC (Nominal)', 'eMBB (Congested)', 'uRLLC (Congested)', 'eMBB (Edge Drop)', 'uRLLC (Edge Drop)'}, ...
    'Location', 'eastoutside', 'FontSize', 9);

% --- Subplot 2: Cross-Scenario Latency Comparison Bar Plot ---
subplot(2,1,2);
hBar = bar(avgLatencies, 0.6, 'EdgeColor', 'none');
hBar(1).FaceColor = [0.15, 0.45, 0.74]; % Soft Blue
hBar(2).FaceColor = [0.85, 0.33, 0.10]; % Deep Red
grid on;
set(gca, 'XTickLabel', {'Nominal Load', 'eMBB Congestion Event', 'uRLLC Edge-Channel Drop'}, 'FontSize', 10);
title('Slice End-to-End Latency Profile Breakdown', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Mean Latency Delay (ms)');
legend({'eMBB Slice Latency Pool', 'uRLLC Slice Latency Pool'}, 'Location', 'northeast');

% Annotate data bars cleanly
for i = 1:size(avgLatencies, 1)
    for j = 1:size(avgLatencies, 2)
        xPos = i + (j - 1.5) * 0.27; % Calculate centered offsets
        yPos = avgLatencies(i, j);
        text(xPos, yPos + 0.5, sprintf('%.2f ms', yPos), 'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 9);
    end
end

%% 6. File Export Sub-System
outputPath = fullfile(outputDir, 'scenario_benchmarks_comparison.png');
fprintf('Exporting high-resolution analytics graphics asset to: %s\n', outputPath);
saveas(hFig, outputPath);

fprintf('\nBenchmarking cycle completed perfectly. Assets cached.\n');