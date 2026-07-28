function [throughputLog, latencyLog, packetDropLog, rbsAssignedLog, ueConfig] = sim_peak_hour(simTime, carrier, slotDuration, gnobPosition, totalRBs)
    fprintf('Running Scenario: Peak Hour (eMBB surge)...\n');
    
    [ueConfig, numUEs] = traffic_generator('PeakHour');
    
    throughputLog  = zeros(numUEs, simTime);
    latencyLog     = zeros(numUEs, simTime);
    packetDropLog  = zeros(numUEs, simTime);
    rbsAssignedLog = zeros(numUEs, simTime);
    avgThroughput  = ones(numUEs, 1) * 500; 
    alpha          = 0.12; 

    for slot = 1:simTime
        [instantaneousRB_Rate, slotDemand] = channel_model(ueConfig, numUEs, gnobPosition, carrier, slotDuration);
        [embbRBsPool, urllcRBsPool, mmtcRBsPool] = dynamic_slicer(ueConfig, slotDemand, totalRBs, instantaneousRB_Rate);
        rbsAssigned = pf_scheduler(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, mmtcRBsPool, numUEs, ueConfig);
        rbsAssignedLog(:, slot) = rbsAssigned;
        

        for idx = 1:numUEs
            potentialBitsTx = rbsAssigned(idx) * instantaneousRB_Rate(idx);
            actualBitsTx = min(potentialBitsTx, slotDemand(idx));
            throughputLog(idx, slot) = actualBitsTx;
            
            avgThroughput(idx) = (1 - alpha) * avgThroughput(idx) + alpha * actualBitsTx;
            
            if rbsAssigned(idx) == 0
                latencyLog(idx, slot) = slotDuration * 1000 * 6; % Increased buffer penalty
                packetDropLog(idx, slot) = slotDemand(idx) * 0.15;
            else
                satisfactionRatio = actualBitsTx / slotDemand(idx);
                latencyLog(idx, slot) = (slotDuration * 1000) + ((1 - satisfactionRatio) * 12);
            end
        end
    end
end
