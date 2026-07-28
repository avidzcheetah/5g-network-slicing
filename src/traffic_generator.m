function [ueConfig, numUEs] = traffic_generator(scenario)
    if nargin < 1
        scenario = 'Normal';
    end
    
    ueConfig = struct('Type', {}, 'Position', {}, 'TrafficLoad', {});
    
    switch scenario
        case 'Normal'
            % Normal Traffic: Standard mix of eMBB and uRLLC
            ueConfig(end+1) = struct('Type', 'eMBB',  'Position', [50, 0, 1.5],   'TrafficLoad', 50e6);
            ueConfig(end+1) = struct('Type', 'eMBB',  'Position', [-60, 20, 1.5], 'TrafficLoad', 40e6);
            ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', [10, 10, 1.5],  'TrafficLoad', 2e6);
            ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', [0, -15, 1.5],  'TrafficLoad', 1.5e6);
            
        case 'PeakHour'
            % Peak Hour: High density of eMBB users with massive throughput demand
            ueConfig(end+1) = struct('Type', 'eMBB',  'Position', [30, 10, 1.5],  'TrafficLoad', 150e6);
            ueConfig(end+1) = struct('Type', 'eMBB',  'Position', [-40, -20, 1.5],'TrafficLoad', 200e6);
            ueConfig(end+1) = struct('Type', 'eMBB',  'Position', [10, 50, 1.5],  'TrafficLoad', 180e6);
            ueConfig(end+1) = struct('Type', 'eMBB',  'Position', [-10, 40, 1.5], 'TrafficLoad', 120e6);
            ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', [5, 5, 1.5],    'TrafficLoad', 2e6);
            
        case 'Emergency'
            % Emergency: Surge in uRLLC users needing ultra-low latency and immediate bandwidth
            ueConfig(end+1) = struct('Type', 'eMBB',  'Position', [80, 80, 1.5],  'TrafficLoad', 20e6);
            ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', [10, 10, 1.5],  'TrafficLoad', 5e6);
            ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', [-10, 15, 1.5], 'TrafficLoad', 8e6);
            ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', [0, 20, 1.5],   'TrafficLoad', 6e6);
            ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', [5, -5, 1.5],   'TrafficLoad', 10e6);
            
        case 'IoTHeavy'
            % IoT Heavy: Dozens of low-bandwidth mMTC (IoT) devices
            ueConfig(end+1) = struct('Type', 'eMBB',  'Position', [50, 0, 1.5],   'TrafficLoad', 40e6);
            ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', [10, 10, 1.5],  'TrafficLoad', 1.5e6);
            
            % Generate 15 IoT devices scattered around
            for i = 1:15
                pos = [(rand-0.5)*200, (rand-0.5)*200, 1.5]; % random position within 100m
                ueConfig(end+1) = struct('Type', 'mMTC', 'Position', pos, 'TrafficLoad', 0.5e6); % 500kbps per IoT
            end
    end

    numUEs = length(ueConfig);
end