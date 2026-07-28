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

    lblThroughput = uilabel(statsPnl, 'Text', 'Total Throughput: --', ...
        'Position', [15 250 230 22], ...
        'FontColor', [0.8 0.9 1.0], 'FontSize', 12);
    lblLatency = uilabel(statsPnl, 'Text', 'Avg Latency: --', ...
        'Position', [15 220 230 22], ...
        'FontColor', [0.8 0.9 1.0], 'FontSize', 12);
    lblFairness = uilabel(statsPnl, 'Text', 'Jain Fairness: --', ...
        'Position', [15 190 230 22], ...
        'FontColor', [0.8 0.9 1.0], 'FontSize', 12);
    lblActiveSlices = uilabel(statsPnl, 'Text', 'Active Slices: --', ...
        'Position', [15 160 230 22], ...
        'FontColor', [0.8 0.9 1.0], 'FontSize', 12);
    lblUsersConnected = uilabel(statsPnl, 'Text', 'Users Connected: --', ...
        'Position', [15 130 230 22], ...
        'FontColor', [0.8 0.9 1.0], 'FontSize', 12);

    % --- Graph Axes (right area, 2x2 grid) ---
    axTP = uiaxes(fig, 'Position', [310 410 370 290]);
    title(axTP, 'Throughput vs Time'); xlabel(axTP, 'Time (ms)'); ylabel(axTP, 'kbps');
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
    title(axDrop, 'Packet Loss'); xlabel(axDrop, 'Time (ms)'); ylabel(axDrop, 'Bits');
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
        totalRBs     = 51;

        [ueConfig, numUEs] = traffic_generator(scenario, numTarget);

        throughputLog = zeros(numUEs, simTime);
        latencyLog    = zeros(numUEs, simTime);
        packetDropLog = zeros(numUEs, simTime);
        rbsLog        = zeros(numUEs, simTime);
        avgThroughput = ones(numUEs, 1) * 500;
        alpha         = 0.12;

        for slot = 1:simTime
            [instantaneousRB_Rate, slotDemand] = channel_model(ueConfig, numUEs, gnobPosition, carrier, slotDuration);
            [embbRBsPool, urllcRBsPool, mmtcRBsPool] = dynamic_slicer(ueConfig, slotDemand, totalRBs, instantaneousRB_Rate);
            rbsAssigned = schedFn(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, mmtcRBsPool, numUEs, ueConfig);
            rbsLog(:, slot) = rbsAssigned;

            for idx = 1:numUEs
                potentialBitsTx = rbsAssigned(idx) * instantaneousRB_Rate(idx);
                actualBitsTx   = min(potentialBitsTx, slotDemand(idx));
                throughputLog(idx, slot) = actualBitsTx;
                avgThroughput(idx) = (1 - alpha) * avgThroughput(idx) + alpha * actualBitsTx;

                if rbsAssigned(idx) == 0
                    latencyLog(idx, slot)    = slotDuration * 1000 * 4;
                    packetDropLog(idx, slot)  = slotDemand(idx) * 0.05;
                else
                    satisfactionRatio = actualBitsTx / slotDemand(idx);
                    latencyLog(idx, slot) = (slotDuration * 1000) + ((1 - satisfactionRatio) * 5);
                end
            end
        end

        % ---- Compute aggregate metrics per slice ----
        timeAxisMs = (1:simTime) * (slotDuration * 1000);
        get_metric = @(data, type) sum(data(arrayfun(@(x) strcmp(x.Type, type), ueConfig), :), 1);
        get_mean   = @(data, type) mean(data(arrayfun(@(x) strcmp(x.Type, type), ueConfig), :), 1, 'omitnan');

        tp_embb  = get_metric(throughputLog, 'eMBB')  ./ 1e3;
        tp_urllc = get_metric(throughputLog, 'uRLLC') ./ 1e3;
        tp_mmtc  = get_metric(throughputLog, 'mMTC')  ./ 1e3;

        lat_embb  = get_mean(latencyLog, 'eMBB');
        lat_urllc = get_mean(latencyLog, 'uRLLC');
        lat_mmtc  = get_mean(latencyLog, 'mMTC');

        rb_embb  = get_metric(rbsLog, 'eMBB');
        rb_urllc = get_metric(rbsLog, 'uRLLC');
        rb_mmtc  = get_metric(rbsLog, 'mMTC');

        drop_embb  = get_metric(packetDropLog, 'eMBB');
        drop_urllc = get_metric(packetDropLog, 'uRLLC');
        drop_mmtc  = get_metric(packetDropLog, 'mMTC');

        % ---- Update Throughput Plot ----
        cla(axTP);
        hold(axTP, 'on'); grid(axTP, 'on');
        if any(tp_embb);  plot(axTP, timeAxisMs, tp_embb,  'b-', 'LineWidth', 1.5); end
        if any(tp_urllc); plot(axTP, timeAxisMs, tp_urllc, 'r-', 'LineWidth', 1.5); end
        if any(tp_mmtc);  plot(axTP, timeAxisMs, tp_mmtc,  'g-', 'LineWidth', 1.5); end
        title(axTP, 'Throughput vs Time'); legend(axTP, {'eMBB','uRLLC','mMTC'}, 'TextColor', 'w', 'Location', 'best');

        % ---- Update Latency Plot ----
        cla(axLat);
        hold(axLat, 'on'); grid(axLat, 'on');
        if ~all(isnan(lat_embb));  plot(axLat, timeAxisMs, lat_embb,  'b-', 'LineWidth', 1.5); end
        if ~all(isnan(lat_urllc)); plot(axLat, timeAxisMs, lat_urllc, 'r-', 'LineWidth', 1.5); end
        if ~all(isnan(lat_mmtc));  plot(axLat, timeAxisMs, lat_mmtc,  'g-', 'LineWidth', 1.5); end
        title(axLat, 'Latency vs Time'); legend(axLat, {'eMBB','uRLLC','mMTC'}, 'TextColor', 'w', 'Location', 'best');

        % ---- Update Bandwidth Allocation Plot ----
        cla(axBW);
        hold(axBW, 'on'); grid(axBW, 'on');
        a = area(axBW, timeAxisMs, [rb_embb', rb_urllc', rb_mmtc']);
        if length(a) >= 1; a(1).FaceColor = [0 0.45 0.74]; end
        if length(a) >= 2; a(2).FaceColor = [0.85 0.33 0.10]; end
        if length(a) >= 3; a(3).FaceColor = [0.47 0.67 0.19]; end
        title(axBW, 'Bandwidth Allocation'); legend(axBW, {'eMBB','uRLLC','mMTC'}, 'TextColor', 'w', 'Location', 'best');
        ylim(axBW, [0 totalRBs + 5]);

        % ---- Update Packet Loss Plot ----
        cla(axDrop);
        hold(axDrop, 'on'); grid(axDrop, 'on');
        if any(drop_embb);  plot(axDrop, timeAxisMs, drop_embb,  'b-', 'LineWidth', 1.5); end
        if any(drop_urllc); plot(axDrop, timeAxisMs, drop_urllc, 'r-', 'LineWidth', 1.5); end
        if any(drop_mmtc);  plot(axDrop, timeAxisMs, drop_mmtc,  'g-', 'LineWidth', 1.5); end
        title(axDrop, 'Packet Loss'); legend(axDrop, {'eMBB','uRLLC','mMTC'}, 'TextColor', 'w', 'Location', 'best');

        % ---- Update Statistics Panel ----
        totalTP = sum(throughputLog(:)) / 1e6;
        avgLat  = mean(latencyLog(:), 'omitnan');
        jain_n  = sum(avgThroughput)^2;
        jain_d  = numUEs * sum(avgThroughput.^2);
        fairness = jain_n / (jain_d + 1e-6);

        haseMBB  = any(arrayfun(@(x) strcmp(x.Type, 'eMBB'), ueConfig));
        hasuRLLC = any(arrayfun(@(x) strcmp(x.Type, 'uRLLC'), ueConfig));
        hasmMTC  = any(arrayfun(@(x) strcmp(x.Type, 'mMTC'), ueConfig));
        activeSlices = haseMBB + hasuRLLC + hasmMTC;

        lblThroughput.Text    = sprintf('Total Throughput: %.2f Mbps', totalTP);
        lblLatency.Text       = sprintf('Avg Latency: %.2f ms', avgLat);
        lblFairness.Text      = sprintf('Jain Fairness: %.4f', fairness);
        lblActiveSlices.Text  = sprintf('Active Slices: %d', activeSlices);
        lblUsersConnected.Text = sprintf('Users Connected: %d', numUEs);

        lblStatus.Text = 'Simulation complete!';
        lblStatus.FontColor = [0.3 1.0 0.4];
    end
end
