clear;
clc;
close all;
format shortG;
%%%format longG
app=NaN(1);
folder1='C:\Users\nlasorte\OneDrive - National Telecommunications and Information Administration\MATLAB2024\Basic_Functions';
cd(folder1)
addpath(folder1)
addpath('C:\Local Matlab Data')
pause(0.1)
top_start_clock=clock;

%%%%%%%Example FDR Calc



%%%%%%%%%FDR Inputs

if_rf=horzcat(0,1,5,10); %%%%%MHz
if_db=horzcat(0,3,20,60);
% % % % % % % 3dB: 1MHz
% % % % % % % 20dB: 5MHz
% % % % % % % 60dB: 10MHz
rx_extrap_loss=-60; %%%%%%%%%RX Extrapolation Slope dB/Decade
tx_extrap_loss=-60; %%%%%%%%%TX Extrapolation Slope dB/Decade

%%%%%%%%%%5d report 100MHz bw: half it with the FDR
OG_tx_rf=fliplr(horzcat(0, 50, 51, 150)); %%%%Frequency MHz
OG_tx_mask=fliplr(horzcat(0, 0.01, 40, 100)); %%%%%%%dB Loss

full_freq_sep=151;  %%%%%%megaherz

%%%%%%%%Calculate the FDR Curve Once
fdr_input_filename=strcat('fdr_array_',num2str(full_freq_sep),'.mat');
[var_exist_input]=persistent_var_exist_with_corruption(app,fdr_input_filename);
if var_exist_input==2
    retry_load=1;
    while(retry_load==1)
        try
            load(fdr_input_filename,'fdr_array')
            pause(0.1)
            retry_load=0;
        catch
            retry_load=1;
            pause(1)
        end
    end
    pause(0.1)
else
    %%%%%%%%%%%%%%LTE Emission Mask
    temp_array_tx_rf=OG_tx_rf;
    temp_array_tx_mask=OG_tx_mask;

    %%%%%%%%%%%%%%Selectivity Data
    temp_array_rx_loss=fliplr(if_db);  %%%%%%%dB Loss
    temp_array_rx_if=fliplr(if_rf); %%%%Frequency MHz

    %%%%%%%%%Calculate the TARS FDR
    tic;
    [FDR_dB,ED,VD,OTR,DeltaFreq,~,trans_mask]=FDR_ModelII_app(app,full_freq_sep,temp_array_tx_rf,temp_array_rx_if,temp_array_tx_mask,temp_array_rx_loss,tx_extrap_loss,rx_extrap_loss);
    toc; %3 Seconds

    %%%%%%%%%%%%%Cut at zero and save
    temp_fdr_array=horzcat(DeltaFreq',FDR_dB);
    zero_idx=nearestpoint_app(app,0,temp_fdr_array(:,1));
    fdr_array=temp_fdr_array(zero_idx:end,:);
    save(fdr_input_filename,'fdr_array')


end


figure;
hold on;
plot(fdr_array(:,1),fdr_array(:,2),'-b')
grid on;
pause(0.1)




end_clock=clock;
total_clock=end_clock-top_start_clock;
total_seconds=total_clock(6)+total_clock(5)*60+total_clock(4)*3600+total_clock(3)*86400;
total_mins=total_seconds/60;
total_hours=total_mins/60;
if total_hours>1
    strcat('Total Hours:',num2str(total_hours))
elseif total_mins>11
    strcat('Total Minutes:',num2str(total_mins))
else
    strcat('Total Seconds:',num2str(total_seconds))
end

'Done'