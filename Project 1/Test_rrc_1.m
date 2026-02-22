L = 4;
span = 8;
beta = 0.25;

rrc = rcosdesign(beta, span, L, 'sqrt');

rrc = rrc / max(abs(rrc));

scale = 2^14;
rrc_fixed = round(rrc * scale);

rrc_hex = dec2hex(typecast(int16(rrc_fixed),'uint16'),4);
cd('C:\Users\Public\Documents')
fid = fopen('rrc_coeff.mem','w');
if fid == -1
    error('File open failed');
end

for i = 1:length(rrc_hex)
    fprintf(fid,'%s\n', rrc_hex(i,:));
end

fclose(fid);