%% 5G Network Slicing Simulator - GUI Application
%  Uses programmatic uifigure (equivalent to App Designer output)
function NetworkSlicingApp()
    addpath('src');
    addpath('scenarios');

    % ===================== BUILD THE UI =====================
    fig = uifigure('Name', '5G Network Slicing Simulator', ...
                   'Position', [200 100 1100 750], ...
                   'Color', [0.12 0.12 0.18]);

    % --- Title Label ---
    uilabel(fig, 'Text', '5G Network Slicing Simulator', ...
        'Position', [30 700 500 35], ...
        'FontSize', 22, 'FontWeight', 'bold', ...
        'FontColor', [0.40 0.75 1.0]);

    % --- Control Panel (left sidebar) ---
    pnl = uipanel(fig, 'Title', 'Controls', ...
        'Position', [20 380 260 300], ...
        'BackgroundColor', [0.17 0.17 0.24], ...
        'ForegroundColor', [0.85 0.85 0.95], ...
        'FontSize', 14, 'FontWeight', 'bold');

    % Scenario Dropdown
    uilabel(pnl, 'Text', 'Scenario', ...
        'Position', [15 240 230 22], ...
        'FontColor', [0.7 0.8 1.0], 'FontSize', 13);
    ddScenario = uidropdown(pnl, ...
        'Items', {'Normal', 'PeakHour', 'Emergency', 'IoTHeavy'}, ...
        'Value', 'Normal', ...
        'Position', [15 210 230 30], ...
        'FontSize', 13);

    % Users Spinner
    uilabel(pnl, 'Text', 'Number of Users', ...
        'Position', [15 170 230 22], ...
        'FontColor', [0.7 0.8 1.0], 'FontSize', 13);
    spnUsers = uispinner(pnl, ...
        'Value', 10, 'Limits', [2 2000], 'Step', 10, ...
        'Position', [15 140 230 30], ...
        'FontSize', 13);

    % Algorithm Dropdown
    uilabel(pnl, 'Text', 'Scheduling Algorithm', ...
        'Position', [15 100 230 22], ...
        'FontColor', [0.7 0.8 1.0], 'FontSize', 13);
    ddAlgorithm = uidropdown(pnl, ...
        'Items', {'Proportional Fair', 'Round Robin', 'Priority', 'WFQ'}, ...
        'Value', 'Proportional Fair', ...
        'Position', [15 70 230 30], ...
        'FontSize', 13);

    % Run Button
    btnRun = uibutton(pnl, 'push', ...
        'Text', 'Run Simulation', ...
        'Position', [15 15 230 40], ...
        'FontSize', 15, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.20 0.55 0.95], ...
        'FontColor', 'w');

    % --- Status Label ---
    lblStatus = uilabel(fig, 'Text', 'Ready.', ...
        'Position', [20 350 260 25], ...
        'FontSize', 12, 'FontColor', [0.5 0.9 0.5]);

    % --- Stats Panel (left sidebar, below controls) ---
    statsPnl = uipanel(fig, 'Title', 'Statistics', ...
        'Position', [20 30 260 310], ...
        'BackgroundColor', [0.17 0.17 0.24], ...
        'ForegroundColor', [0.85 0.85 0.95], ...
        'FontSize', 14, 'FontWeight', 'bold');

    lblScheduler = uilabel(statsPnl, 'Text', 'Scheduler: --', ...
        'Position', [15 250 230 22], ...
        'FontColor', [0.8 0.9 1.0], 'FontSize', 12);
    lblScenario = uilabel(statsPnl, 'Text', 'Scenario: --', ...
        'Position', [15 225 230 22], ...
        'FontColor', [0.8 0.9 1.0], 'FontSize', 12);
    lblThroughput = uilabel(statsPnl, 'Text', 'Total Throughput: --', ...
        'Position', [15 200 230 22], ...
        'FontColor', [0.8 0.9 1.0], 'FontSize', 12);
    lblLatency = uilabel(statsPnl, 'Text', 'Avg Latency: --', ...
        'Position', [15 175 230 22], ...
        'FontColor', [0.8 0.9 1.0], 'FontSize', 12);
    lblFairness = uilabel(statsPnl, 'Text', 'Jain Fairness: --', ...
        'Position', [15 150 230 22], ...
        'FontColor', [0.8 0.9 1.0], 'FontSize', 12);
    lblPacketLoss = uilabel(statsPnl, 'Text', 'Packet Loss: --', ...
        'Position', [15 125 230 22], ...
        'FontColor', [0.8 0.9 1.0], 'FontSize', 12);
    lblActiveSlices = uilabel(statsPnl, 'Text', 'Active Slices: --', ...
        'Position', [15 100 230 22], ...
        'FontColor', [0.8 0.9 1.0], 'FontSize', 12);
    lblUsersConnected = uilabel(statsPnl, 'Text', 'Users Connected: --', ...
        'Position', [15 75 230 22], ...
        'FontColor', [0.8 0.9 1.0], 'FontSize', 12);

    % --- Graph Axes (right area, 2x2 grid) ---
    axTP = uiaxes(fig, 'Position', [310 410 370 290]);
    title(axTP, 'Throughput vs Time'); xlabel(axTP, 'Time (ms)'); ylabel(axTP, 'Mbps');
    axTP.Color = [0.14 0.14 0.20]; axTP.XColor = 'w'; axTP.YColor = 'w';
    axTP.Title.Color = 'w'; axTP.XLabel.Color = 'w'; axTP.YLabel.Color = 'w';

    axLat = uiaxes(fig, 'Position', [710 410 370 290]);
    title(axLat, 'Latency vs Time'); xlabel(axLat, 'Time (ms)'); ylabel(axLat, 'ms');
    axLat.Color = [0.14 0.14 0.20]; axLat.XColor = 'w'; axLat.YColor = 'w';
    axLat.Title.Color = 'w'; axLat.XLabel.Color = 'w'; axLat.YLabel.Color = 'w';

    axBW = uiaxes(fig, 'Position', [310 60 370 290]);
    title(axBW, 'Bandwidth Allocation'); xlabel(axBW, 'Time (ms)'); ylabel(axBW, 'RBs');
    axBW.Color = [0.14 0.14 0.20]; axBW.XColor = 'w'; axBW.YColor = 'w';
    axBW.Title.Color = 'w'; axBW.XLabel.Color = 'w'; axBW.YLabel.Color = 'w';

    axDrop = uiaxes(fig, 'Position', [710 60 370 290]);
    title(axDrop, 'Packet Loss Rate'); xlabel(axDrop, 'Time (ms)'); ylabel(axDrop, '%');
    axDrop.Color = [0.14 0.14 0.20]; axDrop.XColor = 'w'; axDrop.YColor = 'w';
    axDrop.Title.Color = 'w'; axDrop.XLabel.Color = 'w'; axDrop.YLabel.Color = 'w';

    % ===================== BUTTON CALLBACK =====================
    btnRun.ButtonPushedFcn = @(~,~) runSimulation();

    function runSimulation()
        lblStatus.Text = 'Running simulation...';
        lblStatus.FontColor = [1 0.85 0.3];
        drawnow;

        scenario  = ddScenario.Value;
        numTarget = spnUsers.Value;
        algoName  = ddAlgorithm.Value;

        % Map algorithm name to function handle
        switch algoName
            case 'Proportional Fair'; schedFn = @pf_scheduler;
            case 'Round Robin';       schedFn = @rr_scheduler;
            case 'Priority';          schedFn = @priority_scheduler;
            case 'WFQ';               schedFn = @wfq_scheduler;
        end

        % Core parameters
        simTime      = 100;
        carrier      = nrCarrierConfig;
        carrier.SubcarrierSpacing = 30;
        carrier.CyclicPrefix = 'normal';
        slotDuration = 0.5e-3;
        gnobPosition = [0, 0, 10];
        totalRBs     = 273;

        [ueConfig, numUEs] = traffic_generator(scenario, numTarget);

        throughputLog = zeros(numUEs, simTime);
        latencyLog    = zeros(numUEs, simTime);
        packetDropLog = zeros(numUEs, simTime);
        rbsLog        = zeros(numUEs, simTime);
        avgThroughput = ones(numUEs, 1) * 500;
        alpha         = 0.12;

        for slot = 1:simTime
            [instantaneousRB_Rate, slotDemand] = channel_model(ueConfig, numUEs, gnobPosition, carrier, slotDuration);
            [embbRBsPool, urllcRBsPool, mmtcRBsPool] = dynamic_slicer(ueConfig, slotDemand, totalRBs, instantaneousRB_Rate, schedName);
            rbsAssigned = schedFn(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, mmtcRBsPool, numUEs, ueConfig, slotDemand);
            rbsLog(:, slot) = rbsAssigned;

            for idx = 1:numUEs
                potentialBitsTx = rbsAssigned(idx) * instantaneousRB_Rate(idx);
                actualBitsTx   = min(potentialBitsTx, slotDemand(idx));
                throughputLog(idx, slot) = actualBitsTx;
                avgThroughput(idx) = (1 - alpha) * avgThroughput(idx) + alpha * actualBitsTx;

                processingDelay = 0.3 + rand * 0.4;

                if rbsAssigned(idx) == 0 || slotDemand(idx) == 0
                    if strcmp(ueConfig(idx).Type, 'uRLLC')
                        latencyLog(idx, slot) = 5 + rand * 3;
                    elseif strcmp(ueConfig(idx).Type, 'eMBB')
                        latencyLog(idx, slot) = 15 + rand * 10;
                    else
                        latencyLog(idx, slot) = 20 + rand * 30;
                    end
                    if slotDemand(idx) > 0
                        packetDropLog(idx, slot) = slotDemand(idx);
                    end
                else
                    satisfactionRatio = actualBitsTx / max(slotDemand(idx), 1e-9);
                    queueingDelay = (1 - satisfactionRatio) * 8 * (1 + rand * 0.5);

                    if strcmp(ueConfig(idx).Type, 'uRLLC')
                        latencyLog(idx, slot) = processingDelay + 0.2 + queueingDelay * 0.3;
                    elseif strcmp(ueConfig(idx).Type, 'eMBB')
                        latencyLog(idx, slot) = processingDelay + slotDuration*1000 + queueingDelay;
                    else
                        latencyLog(idx, slot) = processingDelay + slotDuration*1000*2 + queueingDelay * 1.5;
                    end

                    packetDropLog(idx, slot) = max(0, slotDemand(idx) - actualBitsTx);
                end
            end
        end

        % ---- Compute aggregate metrics per slice ----
        timeAxisMs = (1:simTime) * (slotDuration * 1000);
        get_metric = @(data, type) sum(data(arrayfun(@(x) strcmp(x.Type, type), ueConfig), :), 1);
        get_mean   = @(data, type) mean(data(arrayfun(@(x) strcmp(x.Type, type), ueConfig), :), 1, 'omitnan');
        count_s    = @(type) sum(arrayfun(@(x) strcmp(x.Type, type), ueConfig));

        % Throughput in Mbps (bits/slot -> bits/s -> Mbps)
        tp_embb  = get_metric(throughputLog, 'eMBB')  ./ slotDuration ./ 1e6;
        tp_urllc = get_metric(throughputLog, 'uRLLC') ./ slotDuration ./ 1e6;
        tp_mmtc  = get_metric(throughputLog, 'mMTC')  ./ slotDuration ./ 1e6;

        lat_embb  = get_mean(latencyLog, 'eMBB');
        lat_urllc = get_mean(latencyLog, 'uRLLC');
        lat_mmtc  = get_mean(latencyLog, 'mMTC');

        rb_embb  = get_metric(rbsLog, 'eMBB');
        rb_urllc = get_metric(rbsLog, 'uRLLC');
        rb_mmtc  = get_metric(rbsLog, 'mMTC');

        % Packet loss rate per slot (%) per slice
        % To get exact percentage per slot: sum(dropped) / sum(demanded)
        tx_embb  = get_metric(throughputLog, 'eMBB');
        tx_urllc = get_metric(throughputLog, 'uRLLC');
        tx_mmtc  = get_metric(throughputLog, 'mMTC');
        
        drop_embb_bits  = get_metric(packetDropLog, 'eMBB');
        drop_urllc_bits = get_metric(packetDropLog, 'uRLLC');
        drop_mmtc_bits  = get_metric(packetDropLog, 'mMTC');
        
        demanded_embb  = tx_embb + drop_embb_bits;
        demanded_urllc = tx_urllc + drop_urllc_bits;
        demanded_mmtc  = tx_mmtc + drop_mmtc_bits;
        
        drop_embb  = drop_embb_bits ./ max(demanded_embb, 1) * 100;
        drop_urllc = drop_urllc_bits ./ max(demanded_urllc, 1) * 100;
        drop_mmtc  = drop_mmtc_bits ./ max(demanded_mmtc, 1) * 100;

        % ---- Update Throughput Plot (Mbps) ----
        cla(axTP);
        hold(axTP, 'on'); grid(axTP, 'on');
        if any(tp_embb);  plot(axTP, timeAxisMs, tp_embb,  'b-', 'LineWidth', 1.5); end
        if any(tp_urllc); plot(axTP, timeAxisMs, tp_urllc, 'r-', 'LineWidth', 1.5); end
        if any(tp_mmtc);  plot(axTP, timeAxisMs, tp_mmtc,  'g-', 'LineWidth', 1.5); end
        title(axTP, 'Throughput vs Time'); ylabel(axTP, 'Mbps');
        legend(axTP, {'eMBB','uRLLC','mMTC'}, 'TextColor', 'w', 'Location', 'best');

        % ---- Update Latency Plot ----
        cla(axLat);
        hold(axLat, 'on'); grid(axLat, 'on');
        if ~all(isnan(lat_embb));  plot(axLat, timeAxisMs, lat_embb,  'b-', 'LineWidth', 1.5); end
        if ~all(isnan(lat_urllc)); plot(axLat, timeAxisMs, lat_urllc, 'r-', 'LineWidth', 1.5); end
        if ~all(isnan(lat_mmtc));  plot(axLat, timeAxisMs, lat_mmtc,  'g-', 'LineWidth', 1.5); end
        title(axLat, 'Latency vs Time'); ylabel(axLat, 'ms');
        legend(axLat, {'eMBB','uRLLC','mMTC'}, 'TextColor', 'w', 'Location', 'best');

        % ---- Update Bandwidth Allocation Plot ----
        cla(axBW);
        hold(axBW, 'on'); grid(axBW, 'on');
        a = area(axBW, timeAxisMs, [rb_embb', rb_urllc', rb_mmtc']);
        if length(a) >= 1; a(1).FaceColor = [0 0.45 0.74]; end
        if length(a) >= 2; a(2).FaceColor = [0.85 0.33 0.10]; end
        if length(a) >= 3; a(3).FaceColor = [0.47 0.67 0.19]; end
        title(axBW, 'Dynamic PRB Allocation'); ylabel(axBW, 'PRBs');
        legend(axBW, {'eMBB','uRLLC','mMTC'}, 'TextColor', 'w', 'Location', 'best');
        ylim(axBW, [0 totalRBs + 5]);

        % ---- Update Packet Loss Rate Plot (%) ----
        cla(axDrop);
        hold(axDrop, 'on'); grid(axDrop, 'on');
        if any(drop_embb);  plot(axDrop, timeAxisMs, drop_embb,  'b-', 'LineWidth', 1.5); end
        if any(drop_urllc); plot(axDrop, timeAxisMs, drop_urllc, 'r-', 'LineWidth', 1.5); end
        if any(drop_mmtc);  plot(axDrop, timeAxisMs, drop_mmtc,  'g-', 'LineWidth', 1.5); end
        title(axDrop, 'Packet Loss Rate'); ylabel(axDrop, '%');
        legend(axDrop, {'eMBB','uRLLC','mMTC'}, 'TextColor', 'w', 'Location', 'best');

        % ---- Update Statistics Panel ----
        totalTP = mean(sum(throughputLog, 1)) / slotDuration / 1e6; % average Mbps
        avgLat  = mean(latencyLog(:), 'omitnan');
        
        % Packet Loss: exact bits dropped vs demanded
        totalDrops = sum(packetDropLog(:));
        totalDemanded = sum(throughputLog(:)) + totalDrops;
        pktLossRate = totalDrops / max(totalDemanded, 1) * 100;

        % Jain's Fairness Index on per-user average throughput (active users only)
        perUserAvgTP = mean(throughputLog, 2);
        activeUsers = perUserAvgTP > 0;
        if sum(activeUsers) > 0
            activeTP = perUserAvgTP(activeUsers);
            fairness = sum(activeTP)^2 / (sum(activeUsers) * sum(activeTP.^2) + 1e-6);
        else
            fairness = 1.0;
        end

        haseMBB  = any(arrayfun(@(x) strcmp(x.Type, 'eMBB'), ueConfig));
        hasuRLLC = any(arrayfun(@(x) strcmp(x.Type, 'uRLLC'), ueConfig));
        hasmMTC  = any(arrayfun(@(x) strcmp(x.Type, 'mMTC'), ueConfig));
        activeSlices = haseMBB + hasuRLLC + hasmMTC;

        lblScheduler.Text      = sprintf('Scheduler: %s', schedName);
        lblScenario.Text       = sprintf('Scenario: %s', scenarioName);
        lblThroughput.Text     = sprintf('Total Throughput: %.2f Mbps', totalTP);
        lblLatency.Text        = sprintf('Avg Latency: %.2f ms', avgLat);
        lblFairness.Text       = sprintf('Jain Fairness: %.4f', fairness);
        lblPacketLoss.Text     = sprintf('Packet Loss: %.2f%%', pktLossRate);
        lblActiveSlices.Text   = sprintf('Active Slices: %d', activeSlices);
        lblUsersConnected.Text = sprintf('Users Connected: %d', numUEs);

        lblStatus.Text = 'Simulation complete!';
        lblStatus.FontColor = [0.3 1.0 0.4];
    end
end
