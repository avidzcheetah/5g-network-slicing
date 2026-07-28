%% Animated 5G Network Slicing Simulation
clear; clc; close all;

addpath('src');
addpath('scenarios');

simTime = 100;
carrier = nrCarrierConfig;
carrier.SubcarrierSpacing = 30;
carrier.CyclicPrefix = 'normal';
slotDuration = 0.5e-3;
gnobPosition = [0, 0, 10];
totalRBs = 273;

% Pre-generate 30 users to simulate joining
numUEs = 30;
ueConfig = struct('Type', {}, 'Position', {}, 'TrafficLoad', {});

% 10 eMBB, 5 uRLLC, 15 mMTC
for i=1:10
    ueConfig(i).Type = 'eMBB';
    r = 20 + 200*rand; theta = 2*pi*rand;
    ueConfig(i).Position = [r*cos(theta), r*sin(theta), 1.5];
    ueConfig(i).TrafficLoad = 150e6;
end
for i=11:15
    ueConfig(i).Type = 'uRLLC';
    r = 50 + 100*rand; theta = 2*pi*rand;
    ueConfig(i).Position = [r*cos(theta), r*sin(theta), 1.5];
    ueConfig(i).TrafficLoad = 5e6;
end
for i=16:30
    ueConfig(i).Type = 'mMTC';
    r = 100 + 400*rand; theta = 2*pi*rand;
    ueConfig(i).Position = [r*cos(theta), r*sin(theta), 1.5];
    ueConfig(i).TrafficLoad = 0.5e6;
end

avgThroughput = ones(numUEs, 1) * 500;
alpha = 0.12;

% Setup UI
hFig = figure('Name', '5G Slicing Animation', 'Color', 'w', 'Position', [100, 100, 1000, 800]);

% Axes
axMap = subplot(2,3,[1 4]); hold on; grid on; title('Network Map');
axBar = subplot(2,3,[2 5]); hold on; grid on; title('Dynamic Bandwidth Slicing');
axLineE = subplot(3,3,3); hold on; grid on; title('eMBB Throughput (Mbps)');
axLineU = subplot(3,3,6); hold on; grid on; title('URLLC Throughput (Mbps)');
axLineM = subplot(3,3,9); hold on; grid on; title('mMTC Throughput (Mbps)');

% Map Legend Dummies
plot(axMap, NaN, NaN, 'k^', 'MarkerFaceColor', 'k', 'DisplayName', 'Base Station');
plot(axMap, NaN, NaN, 'bo', 'MarkerFaceColor', 'b', 'DisplayName', 'eMBB');
plot(axMap, NaN, NaN, 'ro', 'MarkerFaceColor', 'r', 'DisplayName', 'URLLC');
plot(axMap, NaN, NaN, 'go', 'MarkerFaceColor', 'g', 'DisplayName', 'mMTC');
legend(axMap, 'Location', 'northwest');

% Preallocate histories (in Mbps)
tpHistory_eMBB = zeros(1, simTime);
tpHistory_uRLLC = zeros(1, simTime);
tpHistory_mMTC = zeros(1, simTime);
timeAxis = (1:simTime) * slotDuration * 1000;

outputDir = 'results';
if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end
filename = fullfile(outputDir, 'network_animation.gif');
if exist(filename, 'file')
    delete(filename);
end

for slot = 1:simTime
    % "Users joining" logic - reveal 1 user every 3 slots
    activeUsersCount = max(1, min(numUEs, floor(slot/3) + 1)); 
    
    currentUEConfig = ueConfig(1:activeUsersCount);
    numActive = activeUsersCount;
    
    [instantaneousRB_Rate, slotDemand] = channel_model(currentUEConfig, numActive, gnobPosition, carrier, slotDuration);
    [embbRBsPool, urllcRBsPool, mmtcRBsPool] = dynamic_slicer(currentUEConfig, slotDemand, totalRBs, instantaneousRB_Rate, 'Proportional Fair');
    rbsAssigned = pf_scheduler(instantaneousRB_Rate, avgThroughput(1:numActive), embbRBsPool, urllcRBsPool, mmtcRBsPool, numActive, currentUEConfig, slotDemand);
    
    % Update throughput arrays (convert bits/slot -> Mbps)
    tp_embb = 0; tp_urllc = 0; tp_mmtc = 0;
    
    for idx = 1:numActive
        potentialBitsTx = rbsAssigned(idx) * instantaneousRB_Rate(idx);
        actualBitsTx = min(potentialBitsTx, slotDemand(idx));
        
        avgThroughput(idx) = (1 - alpha) * avgThroughput(idx) + alpha * actualBitsTx;
        
        % Convert to Mbps for display
        tp_mbps = actualBitsTx / slotDuration / 1e6;
        
        if strcmp(currentUEConfig(idx).Type, 'eMBB')
            tp_embb = tp_embb + tp_mbps;
        elseif strcmp(currentUEConfig(idx).Type, 'uRLLC')
            tp_urllc = tp_urllc + tp_mbps;
        else
            tp_mmtc = tp_mmtc + tp_mbps;
        end
    end
    
    tpHistory_eMBB(slot) = tp_embb;
    tpHistory_uRLLC(slot) = tp_urllc;
    tpHistory_mMTC(slot) = tp_mmtc;
    
    % ==== DRAW GRAPHICS ====
    % 1. Update Map
    cla(axMap);
    % Recreate legend dummy plots
    plot(axMap, NaN, NaN, 'k^', 'MarkerFaceColor', 'k', 'DisplayName', 'Base Station');
    plot(axMap, NaN, NaN, 'bo', 'MarkerFaceColor', 'b', 'DisplayName', 'eMBB');
    plot(axMap, NaN, NaN, 'ro', 'MarkerFaceColor', 'r', 'DisplayName', 'URLLC');
    plot(axMap, NaN, NaN, 'go', 'MarkerFaceColor', 'g', 'DisplayName', 'mMTC');
    legend(axMap, 'Location', 'northwest');
    
    plot(axMap, gnobPosition(1), gnobPosition(2), 'k^', 'MarkerSize', 12, 'MarkerFaceColor', 'k', 'HandleVisibility', 'off');
    for i=1:numActive
        % Add slight mobility
        currentUEConfig(i).Position(1) = currentUEConfig(i).Position(1) + randn*1.5;
        currentUEConfig(i).Position(2) = currentUEConfig(i).Position(2) + randn*1.5;
        
        pos = currentUEConfig(i).Position;
        if strcmp(currentUEConfig(i).Type, 'eMBB')
            plot(axMap, pos(1), pos(2), 'bo', 'MarkerFaceColor', 'b', 'HandleVisibility', 'off');
            if rbsAssigned(i) > 0
                plot(axMap, [pos(1) gnobPosition(1)], [pos(2) gnobPosition(2)], 'b-', 'Color', [0 0 1 0.2], 'HandleVisibility', 'off');
            end
        elseif strcmp(currentUEConfig(i).Type, 'uRLLC')
            plot(axMap, pos(1), pos(2), 'ro', 'MarkerFaceColor', 'r', 'HandleVisibility', 'off');
            if rbsAssigned(i) > 0
                plot(axMap, [pos(1) gnobPosition(1)], [pos(2) gnobPosition(2)], 'r-', 'Color', [1 0 0 0.4], 'HandleVisibility', 'off');
            end
        else
            plot(axMap, pos(1), pos(2), 'go', 'MarkerFaceColor', 'g', 'HandleVisibility', 'off');
            if rbsAssigned(i) > 0
                plot(axMap, [pos(1) gnobPosition(1)], [pos(2) gnobPosition(2)], 'g-', 'Color', [0 1 0 0.3], 'HandleVisibility', 'off');
            end
        end
    end
    ueConfig(1:numActive) = currentUEConfig; % Save positions for next frame
    
    xlim(axMap, [-500 500]); ylim(axMap, [-500 500]);
    title(axMap, sprintf('Network Map\nActive Users: %d | Frame: %d / %d\nElapsed Time: %.1f ms | Scheduler: PF', numActive, slot, simTime, slot*slotDuration*1000));
    
    % 2. Update Bar
    cla(axBar);
    b = bar(axBar, 1:3, [embbRBsPool, urllcRBsPool, mmtcRBsPool]);
    b.FaceColor = 'flat';
    b.CData(1,:) = [0, 0, 1];
    b.CData(2,:) = [1, 0, 0];
    b.CData(3,:) = [0, 1, 0];
    set(axBar, 'XTick', 1:3, 'XTickLabel', {'eMBB', 'URLLC', 'mMTC'});
    ylim(axBar, [0 totalRBs*1.2]);
    ylabel(axBar, 'Allocated PRBs');
    title(axBar, 'Dynamic PRB Allocation');
    text(axBar, 1, embbRBsPool + 10, sprintf('%d PRB', embbRBsPool), 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
    text(axBar, 2, urllcRBsPool + 10, sprintf('%d PRB', urllcRBsPool), 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
    text(axBar, 3, mmtcRBsPool + 10, sprintf('%d PRB', mmtcRBsPool), 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
    
    % 3. Update Lines (Mbps)
    cla(axLineE); cla(axLineU); cla(axLineM);
    plot(axLineE, timeAxis(1:slot), tpHistory_eMBB(1:slot), 'b-', 'LineWidth', 2);
    plot(axLineU, timeAxis(1:slot), tpHistory_uRLLC(1:slot), 'r-', 'LineWidth', 2);
    plot(axLineM, timeAxis(1:slot), tpHistory_mMTC(1:slot), 'g-', 'LineWidth', 2);
    
    xlim(axLineE, [0 simTime*slotDuration*1000]);
    xlim(axLineU, [0 simTime*slotDuration*1000]);
    xlim(axLineM, [0 simTime*slotDuration*1000]);
    
    ylim(axLineE, [0 max([max(tpHistory_eMBB), 10])*1.2]);
    ylim(axLineU, [0 max([max(tpHistory_uRLLC), 2])*1.2]);
    ylim(axLineM, [0 max([max(tpHistory_mMTC), 1])*1.2]);
    
    ylabel(axLineE, 'Mbps');
    ylabel(axLineU, 'Mbps');
    ylabel(axLineM, 'Mbps');
    xlabel(axLineM, 'Time (ms)');
    
    drawnow;
    
    % Capture GIF Frame
    frame = getframe(hFig);
    im = frame2im(frame);
    [imind, cm] = rgb2ind(im, 256);
    if slot == 1
        imwrite(imind, cm, filename, 'gif', 'Loopcount', inf, 'DelayTime', 0.1);
    else
        imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 0.1);
    end
end
fprintf('\nAnimation successfully exported to %s\n', filename);
