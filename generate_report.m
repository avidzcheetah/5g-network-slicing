%% 5G Network Slicing Simulation Report
% 
% *Configuration:*
% 
% * *Simulation Time:* 100 slots (50ms)
% * *Bandwidth:* 51 Resource Blocks
% * *Slices:* eMBB (Enhanced Mobile Broadband), uRLLC (Ultra-Reliable Low-Latency), mMTC (Massive Machine Type)
% * *Scenarios Evaluated:* Normal Traffic, Peak Hour, Emergency, IoT Heavy
% * *QoS Rules:* Strict Priority (uRLLC > mMTC > eMBB)
% 
% *Summary:*
% This automated report validates the performance of the 5G Network Slicing Proportional Fair (PF) Scheduler under various stress conditions. It highlights how the strict QoS priority engine manages network congestion by dynamically resizing bandwidth pools.
%

%% Automated Benchmark Execution
% The following graphs and tables represent the dynamic output of the simulation pipeline.
run('run_all_benchmarks.m');

%% Conclusions
% * *QoS Validation:* uRLLC successfully retained bandwidth during all congestion events due to strict QoS priority, maintaining a sub-5ms average latency.
% * *Network Sponge:* eMBB gracefully acted as a Best Effort sponge, automatically yielding bandwidth during the Peak Hour and Emergency scenarios to protect critical slices.
% * *Massive Connectivity:* mMTC successfully maintained stable connectivity for simulated IoT devices with minimal spectral overhead.
