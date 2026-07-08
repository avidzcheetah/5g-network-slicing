%% Scenario 2: Severe eMBB Slice Congestion

function [throughputLog, latencyLog, packetDropLog] = sim_embb_congestion(simTime, carrier, slotDuration, gnobPosition, totalRBs)
    fprintf('Running Scenario: Severe eMBB Slice Congestion Stress Test...\n');
    
    [ueConfig, numUEs] = traffic_generator();
    
    % STRESS TEST INJECTION: Massive eMBB demand spikes
    ueConfig(1).TrafficLoad = 300e6; % Override from 50Mbps to 300Mbps
    ueConfig(2).TrafficLoad = 250e6; % Override from 40Mbps to 250Mbps
    
    embbRBsPool  = floor(totalRBs * 0.70); 
    urllcRBsPool = totalRBs - embbRBsPool;  
    
    throughputLog  = zeros(numUEs, simTime);
    latencyLog     = zeros(numUEs, simTime);
    packetDropLog  = zeros(numUEs, simTime);
    avgThroughput  = ones(numUEs, 1) * 500; 
    alpha          = 0.12; 

    for slot = 1:simTime
        [instantaneousRB_Rate, slotDemand] = channel_model(ueConfig, numUEs, gnobPosition, carrier, slotDuration);
        rbsAssigned = pf_scheduler(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, numUEs);
        
        for idx = 1:numUEs
            potentialBitsTx = rbsAssigned(idx) * instantaneousRB_Rate(idx);
            actualBitsTx = min(potentialBitsTx, slotDemand(idx));
            throughputLog(idx, slot) = actualBitsTx;
            
            avgThroughput(idx) = (1 - alpha) * avgThroughput(idx) + alpha * actualBitsTx;
            
            if rbsAssigned(idx) == 0
                latencyLog(idx, slot) = slotDuration * 1000 * 6; % Increased buffer penalty under congestion
                packetDropLog(idx, slot) = slotDemand(idx) * 0.15; % Packet dropping begins
            else
                satisfactionRatio = actualBitsTx / slotDemand(idx);
                latencyLog(idx, slot) = (slotDuration * 1000) + ((1 - satisfactionRatio) * 12);
            end
        end
    end
end