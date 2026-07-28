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
axMap = subplot(2,2,1); hold on; grid on; title('Network Map');
axBar = subplot(2,2,2); hold on; grid on; title('Dynamic Bandwidth Slicing');
axLine = subplot(2,2,[3 4]); hold on; grid on; title('Live Throughput');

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
    [embbRBsPool, urllcRBsPool, mmtcRBsPool] = dynamic_slicer(currentUEConfig, slotDemand, totalRBs, instantaneousRB_Rate);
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
    plot(axMap, gnobPosition(1), gnobPosition(2), 'k^', 'MarkerSize', 12, 'MarkerFaceColor', 'k');
    for i=1:numActive
        pos = currentUEConfig(i).Position;
        if strcmp(currentUEConfig(i).Type, 'eMBB')
            plot(axMap, pos(1), pos(2), 'bo', 'MarkerFaceColor', 'b');
        elseif strcmp(currentUEConfig(i).Type, 'uRLLC')
            plot(axMap, pos(1), pos(2), 'ro', 'MarkerFaceColor', 'r');
        else
            plot(axMap, pos(1), pos(2), 'go', 'MarkerFaceColor', 'g');
        end
    end
    xlim(axMap, [-500 500]); ylim(axMap, [-500 500]);
    title(axMap, sprintf('Network Map (Active Users: %d)', numActive));
    
    % 2. Update Bar
    cla(axBar);
    b = bar(axBar, 1:3, [embbRBsPool, urllcRBsPool, mmtcRBsPool]);
    b.FaceColor = 'flat';
    b.CData(1,:) = [0, 0, 1];
    b.CData(2,:) = [1, 0, 0];
    b.CData(3,:) = [0, 1, 0];
    set(axBar, 'XTickLabel', {'eMBB', 'uRLLC', 'mMTC'});
    ylim(axBar, [0 totalRBs+5]);
    ylabel(axBar, 'Allocated RBs');
    title(axBar, 'Dynamic Slice Resizing');
    
    % 3. Update Line (Mbps)
    cla(axLine);
    plot(axLine, timeAxis(1:slot), tpHistory_eMBB(1:slot), 'b-', 'LineWidth', 2);
    plot(axLine, timeAxis(1:slot), tpHistory_uRLLC(1:slot), 'r-', 'LineWidth', 2);
    plot(axLine, timeAxis(1:slot), tpHistory_mMTC(1:slot), 'g-', 'LineWidth', 2);
    xlim(axLine, [0 simTime*slotDuration*1000]);
    ylim(axLine, [0 max([max(tpHistory_eMBB), max(tpHistory_uRLLC), max(tpHistory_mMTC), 10])*1.2]);
    xlabel(axLine, 'Time (ms)');
    ylabel(axLine, 'Throughput (Mbps)');
    title(axLine, 'Live Results Updating');
    legend(axLine, {'eMBB', 'uRLLC', 'mMTC'}, 'Location', 'northwest');
    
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
