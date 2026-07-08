%% Scenario 1: Nominal Network Load Operations

function [throughputLog, latencyLog, packetDropLog] = sim_nominal_load(simTime, carrier, slotDuration, gnobPosition, totalRBs)
    fprintf('Running Scenario: Nominal Network Operations...\n');
    
    % Initialize structural components from our decoupled src folder
    [ueConfig, numUEs] = traffic_generator();
    
    % Define Slice boundaries (Standard 70/30 split)
    embbRBsPool  = floor(totalRBs * 0.70); 
    urllcRBsPool = totalRBs - embbRBsPool;  
    
    % Trackers
    throughputLog  = zeros(numUEs, simTime);
    latencyLog     = zeros(numUEs, simTime);
    packetDropLog  = zeros(numUEs, simTime);
    avgThroughput  = ones(numUEs, 1) * 500; 
    alpha          = 0.12; 

    % Run simulation timeline
    for slot = 1:simTime
        [instantaneousRB_Rate, slotDemand] = channel_model(ueConfig, numUEs, gnobPosition, carrier, slotDuration);
        rbsAssigned = pf_scheduler(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, numUEs);
        
        for idx = 1:numUEs
            potentialBitsTx = rbsAssigned(idx) * instantaneousRB_Rate(idx);
            actualBitsTx = min(potentialBitsTx, slotDemand(idx));
            throughputLog(idx, slot) = actualBitsTx;
            
            avgThroughput(idx) = (1 - alpha) * avgThroughput(idx) + alpha * actualBitsTx;
            
            % Nominal Latency calculation
            if rbsAssigned(idx) == 0
                latencyLog(idx, slot) = slotDuration * 1000 * 4;
            else
                satisfactionRatio = actualBitsTx / slotDemand(idx);
                latencyLog(idx, slot) = (slotDuration * 1000) + ((1 - satisfactionRatio) * 5);
            end
        end
    end
end