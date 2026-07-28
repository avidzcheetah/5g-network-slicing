%% evaluate_schedulers.m
% Evaluates multiple scheduling algorithms to produce an academic benchmark
clear; clc; close all;

addpath('src');
addpath('scenarios');

fprintf('============================================================\n');
fprintf('   5G SCHEDULING ALGORITHM EVALUATION \n');
fprintf('============================================================\n\n');

fprintf('Initializing Simulation Environment for Academic Evaluation...\n');
simTime = 100;                 
carrier = nrCarrierConfig;
carrier.SubcarrierSpacing = 30; 
carrier.CyclicPrefix = 'normal';
slotDuration = 0.5e-3; 
gnobPosition = [0, 0, 10];      
totalRBs     = 273; 

[ueConfig, numUEs] = traffic_generator('Normal');

% Define internal runner
function [tp_mbps, avg_lat, fairness, pktLoss] = run_sim_with_scheduler(schedFunc, ueConfig, numUEs, simTime, gnobPosition, carrier, slotDuration, totalRBs)
    throughputLog  = zeros(numUEs, simTime);
    latencyLog     = zeros(numUEs, simTime);
    packetDropLog  = zeros(numUEs, simTime);
    avgThroughput  = ones(numUEs, 1) * 500; 
    alpha          = 0.12; 
    
    for slot = 1:simTime
        [instantaneousRB_Rate, slotDemand] = channel_model(ueConfig, numUEs, gnobPosition, carrier, slotDuration);
        [embbRBsPool, urllcRBsPool, mmtcRBsPool] = dynamic_slicer(ueConfig, slotDemand, totalRBs, instantaneousRB_Rate);
        rbsAssigned = schedFunc(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, mmtcRBsPool, numUEs, ueConfig);
        
        for idx = 1:numUEs
            potentialBitsTx = rbsAssigned(idx) * instantaneousRB_Rate(idx);
            actualBitsTx = min(potentialBitsTx, slotDemand(idx));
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
                    packetDropLog(idx, slot) = 1;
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
                
                if satisfactionRatio < 0.5
                    packetDropLog(idx, slot) = 1;
                end
            end
        end
    end
    
    tp_mbps = mean(sum(throughputLog, 1)) / slotDuration / 1e6; % Average total Mbps
    avg_lat = mean(latencyLog(:), 'omitnan'); % ms
    
    activeSlots = sum(throughputLog(:) > 0 | packetDropLog(:) > 0);
    pktLoss = sum(packetDropLog(:)) / max(activeSlots, 1) * 100; % %
    
    % Jain's Fairness Index on per-user average throughput
    perUserAvgTP = mean(throughputLog, 2);
    activeUsers = perUserAvgTP > 0;
    if sum(activeUsers) > 0
        activeTP = perUserAvgTP(activeUsers);
        fairness = sum(activeTP)^2 / (sum(activeUsers) * sum(activeTP.^2) + 1e-6);
    else
        fairness = 1.0;
    end
end

fprintf('Evaluating Proportional Fair Scheduler...\n');
[tp_pf, lat_pf, f_pf, pl_pf] = run_sim_with_scheduler(@pf_scheduler, ueConfig, numUEs, simTime, gnobPosition, carrier, slotDuration, totalRBs);

fprintf('Evaluating Round Robin Scheduler...\n');
[tp_rr, lat_rr, f_rr, pl_rr] = run_sim_with_scheduler(@rr_scheduler, ueConfig, numUEs, simTime, gnobPosition, carrier, slotDuration, totalRBs);

fprintf('Evaluating Priority Scheduler...\n');
[tp_pr, lat_pr, f_pr, pl_pr] = run_sim_with_scheduler(@priority_scheduler, ueConfig, numUEs, simTime, gnobPosition, carrier, slotDuration, totalRBs);

fprintf('Evaluating Weighted Fair Queuing (WFQ)...\n');
[tp_wfq, lat_wfq, f_wfq, pl_wfq] = run_sim_with_scheduler(@wfq_scheduler, ueConfig, numUEs, simTime, gnobPosition, carrier, slotDuration, totalRBs);

fprintf('\nEvaluation Complete.\n');

% Print computed academic comparison matrix
fprintf('\n============================================================\n');
fprintf('           SCHEDULER ACADEMIC COMPARISON\n');
fprintf('============================================================\n');
fprintf('Algorithm\tThroughput\tLatency\t\tFairness\tPkt Loss\n');
fprintf('------------------------------------------------------------\n');
fprintf('Prop. Fair\t%.1f Mbps\t%.1f ms\t\t%.4f\t\t%.1f%%\n', tp_pf, lat_pf, f_pf, pl_pf);
fprintf('Round Robin\t%.1f Mbps\t%.1f ms\t\t%.4f\t\t%.1f%%\n', tp_rr, lat_rr, f_rr, pl_rr);
fprintf('Priority\t%.1f Mbps\t%.1f ms\t\t%.4f\t\t%.1f%%\n', tp_pr, lat_pr, f_pr, pl_pr);
fprintf('WFQ\t\t%.1f Mbps\t%.1f ms\t\t%.4f\t\t%.1f%%\n', tp_wfq, lat_wfq, f_wfq, pl_wfq);
fprintf('============================================================\n');
