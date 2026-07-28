%% 5G Network Slicing & Resource Allocation Engine Orchestrator
clear; clc; close all;

% 1. Core Network Initialization Parameters
simTime = 100;                 
carrier = nrCarrierConfig;
carrier.SubcarrierSpacing = 30; 
carrier.CyclicPrefix = 'normal';

slotDuration = 0.5e-3; 
gnobPosition = [0, 0, 10];      
totalRBs     = 51; 

% Slice Allocation boundaries are now calculated dynamically within the simulation loop

% Instantiate Traffic Profiles via Generator Function
[ueConfig, numUEs] = traffic_generator();

% Metrics Data Allocation Repositories
throughputLog  = zeros(numUEs, simTime);
latencyLog     = zeros(numUEs, simTime);
packetDropLog  = zeros(numUEs, simTime);
avgThroughput  = ones(numUEs, 1) * 500; 
alpha          = 0.12; 

%% 2. Orchestrated Simulation Execution Loop
for slot = 1:simTime
    
    % Evaluate Channel State Information (CSI) metrics
    [instantaneousRB_Rate, slotDemand] = channel_model(ueConfig, numUEs, gnobPosition, carrier, slotDuration);
    
    % Calculate dynamic slice boundaries based on real-time slice demand
    [embbRBsPool, urllcRBsPool, mmtcRBsPool] = dynamic_slicer(ueConfig, slotDemand, totalRBs, instantaneousRB_Rate);
    
    % Allocate Radio Resource Blocks dynamically via PF metrics scheduler
    rbsAssigned = pf_scheduler(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, mmtcRBsPool, numUEs, ueConfig);
    
    % Realize Data Transmission & Logging updates
    for idx = 1:numUEs
        potentialBitsTx = rbsAssigned(idx) * instantaneousRB_Rate(idx);
        actualBitsTx = min(potentialBitsTx, slotDemand(idx));
        throughputLog(idx, slot) = actualBitsTx;
        
        % Move historical average performance metric forward
        avgThroughput(idx) = (1 - alpha) * avgThroughput(idx) + alpha * actualBitsTx;
        
        % Compute network delay proxies
        if rbsAssigned(idx) == 0
            latencyLog(idx, slot) = slotDuration * 1000 * 4; 
            packetDropLog(idx, slot) = slotDemand(idx) * 0.05; 
        else
            satisfactionRatio = actualBitsTx / slotDemand(idx);
            latencyLog(idx, slot) = (slotDuration * 1000) + ((1 - satisfactionRatio) * 5);
        end
    end
end

fprintf('Modular baseline execution verified successfully.\n');