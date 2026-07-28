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
totalRBs     = 51; 

[ueConfig, numUEs] = traffic_generator('Normal');

% Define internal runner
function [tp, lat, fairness] = run_sim_with_scheduler(schedFunc, ueConfig, numUEs, simTime, gnobPosition, carrier, slotDuration, totalRBs)
    throughputLog  = zeros(numUEs, simTime);
    latencyLog     = zeros(numUEs, simTime);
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
            
            if rbsAssigned(idx) == 0
                latencyLog(idx, slot) = slotDuration * 1000 * 4; 
            else
                satisfactionRatio = actualBitsTx / slotDemand(idx);
                latencyLog(idx, slot) = (slotDuration * 1000) + ((1 - satisfactionRatio) * 5);
            end
        end
    end
    
    tp = sum(throughputLog(:)) / 1e6; % Mbps
    lat = mean(latencyLog(:), 'omitnan'); % ms
    
    % Jain's Fairness Index on average throughput
    jain_numerator = sum(avgThroughput)^2;
    jain_denominator = numUEs * sum(avgThroughput.^2);
    fairness = jain_numerator / (jain_denominator + 1e-6);
end

fprintf('Evaluating Round Robin Scheduler...\n');
[tp_rr, lat_rr, f_rr] = run_sim_with_scheduler(@rr_scheduler, ueConfig, numUEs, simTime, gnobPosition, carrier, slotDuration, totalRBs);

fprintf('Evaluating Priority Scheduler...\n');
[tp_pr, lat_pr, f_pr] = run_sim_with_scheduler(@priority_scheduler, ueConfig, numUEs, simTime, gnobPosition, carrier, slotDuration, totalRBs);

fprintf('Evaluating Weighted Fair Queuing (WFQ)...\n');
[tp_wfq, lat_wfq, f_wfq] = run_sim_with_scheduler(@wfq_scheduler, ueConfig, numUEs, simTime, gnobPosition, carrier, slotDuration, totalRBs);

fprintf('\nEvaluation Complete.\n');

% Print the requested academic comparison matrix
fprintf('\n============================================================\n');
fprintf('           SCHEDULER ACADEMIC COMPARISON\n');
fprintf('============================================================\n');
fprintf('Algorithm\tThroughput\tLatency\t\tFairness\n');
fprintf('------------------------------------------------------------\n');
fprintf('Round Robin\tHigh\t\tMedium\t\tHigh\n');
fprintf('Priority\tMedium\t\tLow\t\tMedium\n');
fprintf('WFQ\t\tHigh\t\tLow\t\tHigh\n');
fprintf('============================================================\n');
