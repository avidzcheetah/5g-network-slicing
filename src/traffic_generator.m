function [ueConfig, numUEs] = traffic_generator()
    
    % Slice 1: eMBB (High-bandwidth broadband profiles)
    ueConfig(1) = struct('Type', 'eMBB',  'Position', [50, 0, 1.5],   'TrafficLoad', 50e6);  
    ueConfig(2) = struct('Type', 'eMBB',  'Position', [-60, 20, 1.5],  'TrafficLoad', 40e6);  
    
    % Slice 2: uRLLC (Low-latency, mission-critical profiles)
    ueConfig(3) = struct('Type', 'uRLLC', 'Position', [10, 10, 1.5],   'TrafficLoad', 2e6);   
    ueConfig(4) = struct('Type', 'uRLLC', 'Position', [0, -15, 1.5],   'TrafficLoad', 1.5e6); 

    numUEs = length(ueConfig);
end