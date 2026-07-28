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
totalRBs     = 51; 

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
    rbsAssigned = pf_scheduler(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, mmtcRBsPool, numUEs, ueConfig);
    
    for idx = 1:numUEs
        potentialBitsTx = rbsAssigned(idx) * instantaneousRB_Rate(idx);
        actualBitsTx = min(potentialBitsTx, slotDemand(idx));
        throughputLog(idx, slot) = actualBitsTx;
        avgThroughput(idx) = (1 - alpha) * avgThroughput(idx) + alpha * actualBitsTx;
        
        if rbsAssigned(idx) == 0
            latencyLog(idx, slot) = slotDuration * 1000 * 4; 
            packetDropLog(idx, slot) = slotDemand(idx) * 0.05; 
        else
            satisfactionRatio = actualBitsTx / slotDemand(idx);
            latencyLog(idx, slot) = (slotDuration * 1000) + ((1 - satisfactionRatio) * 5);
        end
    end
end

fprintf('\n============================================================\n');
fprintf('Simulation complete! Analytics processed successfully.\n');
fprintf('============================================================\n');
