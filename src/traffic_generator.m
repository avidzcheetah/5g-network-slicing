function [ueConfig, numUEs] = traffic_generator(scenario, numUEs_target)
    if nargin < 1
        scenario = 'Normal';
    end
    if nargin < 2
        numUEs_target = 0; % 0 means use default hardcoded scenario
    end
    
    ueConfig = struct('Type', {}, 'Position', {}, 'TrafficLoad', {});
    
    % If a custom target is provided, generate random users based on scenario probability
    if numUEs_target > 0
        scaleFactor = max(1, numUEs_target / 10); % Baseline scale is 10 users
        for i = 1:numUEs_target
            r = rand;
            pos = [(rand-0.5)*200, (rand-0.5)*200, 1.5]; % random position within 100m
            switch scenario
                case 'Normal'
                    % 70% eMBB, 30% uRLLC
                    if r < 0.7
                        ueConfig(end+1) = struct('Type', 'eMBB', 'Position', pos, 'TrafficLoad', (40e6 + rand*20e6) / scaleFactor);
                    else
                        ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', pos, 'TrafficLoad', (1.5e6 + rand*1e6) / scaleFactor);
                    end
                case 'PeakHour'
                    % 90% eMBB (high load), 10% uRLLC
                    if r < 0.9
                        ueConfig(end+1) = struct('Type', 'eMBB', 'Position', pos, 'TrafficLoad', (150e6 + rand*50e6) / scaleFactor);
                    else
                        ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', pos, 'TrafficLoad', 2e6 / scaleFactor);
                    end
                case 'Emergency'
                    % 20% eMBB, 80% uRLLC
                    if r < 0.2
                        ueConfig(end+1) = struct('Type', 'eMBB', 'Position', pos, 'TrafficLoad', 20e6 / scaleFactor);
                    else
                        ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', pos, 'TrafficLoad', (6e6 + rand*4e6) / scaleFactor);
                    end
                case 'IoTHeavy'
                    % 10% eMBB, 5% uRLLC, 85% mMTC
                    if r < 0.10
                        ueConfig(end+1) = struct('Type', 'eMBB', 'Position', pos, 'TrafficLoad', 40e6 / scaleFactor);
                    elseif r < 0.15
                        ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', pos, 'TrafficLoad', 1.5e6 / scaleFactor);
                    else
                        ueConfig(end+1) = struct('Type', 'mMTC', 'Position', pos, 'TrafficLoad', 0.5e6 / scaleFactor);
                    end
            end
        end
    else
        % Default hardcoded scenarios
        switch scenario
            case 'Normal'
                ueConfig(end+1) = struct('Type', 'eMBB',  'Position', [50, 0, 1.5],   'TrafficLoad', 150e6);
                ueConfig(end+1) = struct('Type', 'eMBB',  'Position', [-60, 20, 1.5], 'TrafficLoad', 140e6);
                ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', [10, 10, 1.5],  'TrafficLoad', 12e6);
                ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', [0, -15, 1.5],  'TrafficLoad', 15e6);
                ueConfig(end+1) = struct('Type', 'mMTC',  'Position', [-20, 30, 1.5], 'TrafficLoad', 2.5e6);
                ueConfig(end+1) = struct('Type', 'mMTC',  'Position', [40, -10, 1.5], 'TrafficLoad', 2.5e6);
                
            case 'PeakHour'
                ueConfig(end+1) = struct('Type', 'eMBB',  'Position', [30, 10, 1.5],  'TrafficLoad', 250e6);
                ueConfig(end+1) = struct('Type', 'eMBB',  'Position', [-40, -20, 1.5],'TrafficLoad', 300e6);
                ueConfig(end+1) = struct('Type', 'eMBB',  'Position', [10, 50, 1.5],  'TrafficLoad', 280e6);
                ueConfig(end+1) = struct('Type', 'eMBB',  'Position', [-10, 40, 1.5], 'TrafficLoad', 220e6);
                ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', [5, 5, 1.5],    'TrafficLoad', 12e6);
                ueConfig(end+1) = struct('Type', 'mMTC',  'Position', [-20, -30, 1.5],'TrafficLoad', 5e6);
                
            case 'Emergency'
                ueConfig(end+1) = struct('Type', 'eMBB',  'Position', [80, 80, 1.5],  'TrafficLoad', 20e6);
                ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', [10, 10, 1.5],  'TrafficLoad', 5e6);
                ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', [-10, 15, 1.5], 'TrafficLoad', 8e6);
                ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', [0, 20, 1.5],   'TrafficLoad', 6e6);
                ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', [5, -5, 1.5],   'TrafficLoad', 10e6);
                
            case 'IoTHeavy'
                ueConfig(end+1) = struct('Type', 'eMBB',  'Position', [50, 0, 1.5],   'TrafficLoad', 40e6);
                ueConfig(end+1) = struct('Type', 'uRLLC', 'Position', [10, 10, 1.5],  'TrafficLoad', 1.5e6);
                
                for i = 1:15
                    pos = [(rand-0.5)*200, (rand-0.5)*200, 1.5];
                    ueConfig(end+1) = struct('Type', 'mMTC', 'Position', pos, 'TrafficLoad', 0.5e6);
                end
        end
    end

    numUEs = length(ueConfig);
end