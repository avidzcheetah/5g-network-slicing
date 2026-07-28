function [instantaneousRB_Rate, slotDemand] = channel_model(ueConfig, numUEs, gnobPosition, carrier, slotDuration)
    % 3GPP-compliant channel model for 5G NR at 3.5 GHz (FR1)
    
    instantaneousRB_Rate = zeros(numUEs, 1);
    slotDemand           = zeros(numUEs, 1);
    
    rbBandwidth = 12 * (carrier.SubcarrierSpacing * 1e3); % Hz per RB (360 kHz for 30 kHz SCS)
    
    % gNB transmit power budget
    txPowerTotal_dBm = 46;   % typical macro gNB total power
    numSystemRBs = 51;
    txPowerPerRB_dBm = txPowerTotal_dBm - 10*log10(numSystemRBs); % ~28.9 dBm per RB
    
    % Thermal noise power per RB: N = kTB + NF
    noiseFigure_dB = 7;      % typical UE noise figure
    noisePower_dBm = -174 + 10*log10(rbBandwidth) + noiseFigure_dB; % ~-111.4 dBm
    
    for idx = 1:numUEs
        distance = max(norm(ueConfig(idx).Position - gnobPosition), 10); % enforce min 10m
        
        % 3GPP UMi NLOS path loss at 3.5 GHz (TR 38.901)
        pathLoss_dB = 35.3*log10(distance) + 22.4 + 21.3*log10(3.5);
        
        % Shadow fading (log-normal, sigma=7.82 dB per 3GPP UMi NLOS)
        shadowFading_dB = randn * 7.82;
        
        % Small-scale Rayleigh fading (exponential power in linear domain)
        rayleighLinear = -log(max(rand, 0.01)); % exponential rv, mean=1, always positive
        fastFading_dB  = 10*log10(rayleighLinear);
        
        % Total effective path loss
        totalLoss_dB = pathLoss_dB + shadowFading_dB - fastFading_dB;
        
        % Received SNR per RB (dB)
        snr_dB = txPowerPerRB_dBm - totalLoss_dB - noisePower_dBm;
        snr_dB = max(min(snr_dB, 30), -5); % clamp to realistic range
        snrLinear = 10^(snr_dB / 10);
        
        % Shannon capacity per RB (bits/s), with 0.75 efficiency factor
        spectralEfficiency = log2(1 + snrLinear);
        ratePerRB_bps = rbBandwidth * spectralEfficiency * 0.75;
        
        % Bits transmittable per RB per slot
        instantaneousRB_Rate(idx) = ratePerRB_bps * slotDuration;
        
        % Traffic demand with realistic burstiness (duty cycle)
        if strcmp(ueConfig(idx).Type, 'eMBB')
            isBurst = rand < 0.4; % 40% duty cycle
        elseif strcmp(ueConfig(idx).Type, 'uRLLC')
            isBurst = rand < 0.2; % 20% duty cycle
        else
            isBurst = rand < 0.1; % 10% duty cycle
        end
        
        if isBurst
            % Add jitter to the requested load
            slotDemand(idx) = ueConfig(idx).TrafficLoad * slotDuration * (0.8 + 0.4*rand);
        else
            slotDemand(idx) = 0;
        end
    end
end