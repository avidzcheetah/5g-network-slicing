function [throughputLog, latencyLog, packetDropLog, rbsAssignedLog, ueConfig] = sim_iot_heavy(simTime, carrier, slotDuration, gnobPosition, totalRBs)
    fprintf('Running Scenario: IoT Heavy (Massive mMTC devices)...\n');
    
    [ueConfig, numUEs] = traffic_generator('IoTHeavy');
    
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
end
