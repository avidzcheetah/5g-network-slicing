%% Scenario 3: uRLLC Critical Edge-Channel Drop

function [throughputLog, latencyLog, packetDropLog] = sim_urllc_critical(simTime, carrier, slotDuration, gnobPosition, totalRBs)
    fprintf('Running Scenario: uRLLC Critical Channel Degradation Stress Test...\n');
    
    [ueConfig, numUEs] = traffic_generator();
    
    % STRESS TEST INJECTION: Move uRLLC devices far away to the cell edge
    ueConfig(3).Position = [90, 85, 1.5];   % Massive path loss induction
    ueConfig(4).Position = [0, -95, 1.5];  
    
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
                latencyLog(idx, slot) = slotDuration * 1000 * 8; 
                packetDropLog(idx, slot) = slotDemand(idx) * 0.20;
            else
                satisfactionRatio = actualBitsTx / slotDemand(idx);
                % Latency explodes if spectral efficiency drops too low to meet slot demands
                latencyLog(idx, slot) = (slotDuration * 1000) + ((1 - satisfactionRatio) * 25);
            end
        end
    end
end