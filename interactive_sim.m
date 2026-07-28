%% 5G Network Slicing Interactive Simulator
clear; clc; close all;

addpath('src');
addpath('scenarios');

fprintf('============================================================\n');
fprintf('   5G NR INTERACTIVE SIMULATOR \n');
fprintf('============================================================\n\n');

% Interactive Prompts
fprintf('Select Scenario:\n');
fprintf('1. Normal Traffic\n');
fprintf('2. Peak Hour (eMBB surge)\n');
fprintf('3. Emergency (uRLLC priority)\n');
fprintf('4. IoT Heavy (Massive mMTC devices)\n');
scenarioChoice = input('Enter Choice (1-4): ');

scenarioNames = {'Normal', 'PeakHour', 'Emergency', 'IoTHeavy'};
if isempty(scenarioChoice) || scenarioChoice < 1 || scenarioChoice > 4
    scenarioChoice = 1;
end
selectedScenario = scenarioNames{scenarioChoice};

numUsers = input('Enter Number of Users (e.g. 50): ');
if isempty(numUsers) || numUsers < 1
    numUsers = 0; % Use defaults
end

fprintf('\nInitializing Simulator for [%s] with [%d] Target Users...\n', selectedScenario, numUsers);

% 1. Core Network Initialization Parameters
simTime = 100;                 
carrier = nrCarrierConfig;
carrier.SubcarrierSpacing = 30; 
carrier.CyclicPrefix = 'normal';
slotDuration = 0.5e-3; 
gnobPosition = [0, 0, 10];      
totalRBs     = 273; 

% Instantiate Traffic Profiles via Generator Function
[ueConfig, numUEs] = traffic_generator(selectedScenario, numUsers);
fprintf('Successfully generated %d active users.\n', numUEs);

% Metrics Data Allocation Repositories
throughputLog  = zeros(numUEs, simTime);
latencyLog     = zeros(numUEs, simTime);
packetDropLog  = zeros(numUEs, simTime);
avgThroughput  = ones(numUEs, 1) * 500; 
alpha          = 0.12; 

%% 2. Orchestrated Simulation Execution Loop
for slot = 1:simTime
    [instantaneousRB_Rate, slotDemand] = channel_model(ueConfig, numUEs, gnobPosition, carrier, slotDuration);
    [embbRBsPool, urllcRBsPool, mmtcRBsPool] = dynamic_slicer(ueConfig, slotDemand, totalRBs, instantaneousRB_Rate);
    rbsAssigned = pf_scheduler(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, mmtcRBsPool, numUEs, ueConfig, slotDemand);
    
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

fprintf('\n============================================================\n');
fprintf('Simulation complete! Analytics processed successfully.\n');
fprintf('============================================================\n');
