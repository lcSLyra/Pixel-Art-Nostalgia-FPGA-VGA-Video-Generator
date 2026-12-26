library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use ieee.numeric_std.all;

entity Pixels is
	Port (CLK : in STD_LOGIC;
	      RST : in STD_LOGIC;
			sw0 : in STD_LOGIC;
			sw1 : in STD_LOGIC;
			sw2 : in STD_LOGIC;
			sw3 : in STD_LOGIC;
			sw4 : in STD_LOGIC;
			sw5 : in STD_LOGIC;
			sw6 : in STD_LOGIC;
			sw7 : in STD_LOGIC;
			sw8 : in STD_LOGIC;
			botao : in STD_LOGIC;
         HSYNC : out STD_LOGIC;
	      VSYNC : out STD_LOGIC;
	      RED : out STD_LOGIC_VECTOR (3 downto 0);
			GREEN : out STD_LOGIC_VECTOR (3 downto 0);
			BLUE : out STD_LOGIC_VECTOR (3 downto 0));
end Pixels;

architecture final of Pixels is
	signal clk25 : std_logic := '0';

	constant HD : integer := 639;
	constant HFP : integer := 16;
	constant HSP : integer := 96;
	constant HBP : integer := 48;

	constant VD : integer := 479;
	constant VFP : integer := 10;
	constant VSP : integer := 2;
	constant VBP : integer := 33;

	signal hPos : integer := 0;
	signal vPos : integer := 0;

	signal var : std_logic_vector(2 downto 0);
	
	type state_type is (S0, S1, S2, S3, s4);
	signal count : integer range 0 to 16666666 := 0;
	signal counter : integer range 0 to 2 := 0;
	signal current_state, next_state : state_type;

	
	signal videoOn : std_logic := '0';
	
begin

clk_div : process(CLK)
	begin
		if(CLK'event AND clk = '1') then
			clk25 <= not clk25;
		end if;
	end process;

Horizontal_position_counter:process(clk25, RST)
	begin
		if(RST = '1') then
			hPos <= 0;
		elsif(clk25'event and clk25 = '1') then
			if(hPos = (HD + HFP + HSP + HBP)) then
				hPos <= 0;
			else
				hPos <= hPos + 1;
			end if;
		end if;
	
end process;

Vertical_position_counter : process(clk25, RST, hPos)
begin
	if(RST = '1') then
		vPos <= 0;
	elsif(clk25'event and clk25 = '1') then
		if(hPos = (HD + HFP + HSP + HBP)) then
			if(vPos = (VD + VFP + VSP + VBP)) then
				vPos <= 0;
		   else
			   vPos <= vPos + 1;
		   end if;
	   end if;
	end if;
end process;

Horizontal_Synchronization : process(clk25, RST, hPos)
begin
	if(RST = '1') then
		HSYNC <= '0';
	elsif(clk25'event and clk25 = '1') then
		if((hPos <= (HD + HFP)) or (hPos > HD + HFP + HSP)) then
			HSYNC <= '1';
		else
			HSYNC <= '0';
		end if;
	end if;
end process; 

Vertical_Synchronization : process(clk25, RST, vPos)
begin
	if(RST = '1') then
		VSYNC <= '0';
	elsif(clk25'event and clk25 = '1') then
		if((vPos <= (VD + VFP)) or (vPos > VD + VFP + VSP)) then
			VSYNC <= '1';
		else
			VSYNC <= '0';
		end if;
	end if;
end process; 
 
video_on : process(clk25, RST, hPos, vPos)
begin 
	if(RST = '1') then
		videoOn <= '0';
	elsif(clk25'event and clk25 = '1') then
		if(hPos <= HD and vPos <= VD) then
			videoOn <= '1';
		else
			videoOn <= '0';
		end if;
	end if;
end process;

state_transition_process : process(clk, RST)
    begin
        if RST = '1' then
            current_state <= s0;
				count <= 0;
				counter <= 0;
        elsif rising_edge(clk) then
            current_state <= next_state;
				count <= count + 1;
				if(count = 16666665) then
					counter <= counter + 1;
					if (counter = 2) then
						counter <= 0;
					end if;	
				end if;
			end if;
end process;

    -- Next state logic
 next_state_logic : process(current_state, count)
    begin
        case current_state is
            when s0 =>
                if counter = 1 then
                    next_state <= s1;
                else
                    next_state <= s0;
                end if;
            when s1 =>
                if counter = 1 then
                    next_state <= s2;
                else
                    next_state <= s1;
                end if;
            when s2 =>
                if counter = 1 then
                    next_state <= s3;
                else
                    next_state <= s2;
                end if;
            when s3 =>
                if counter = 1 then
                    next_state <= s4;
                else
                    next_state <= s3;
                end if;
			   when s4 =>
                if counter = 1 then
                    next_state <= s0;
                else
                    next_state <= s4;
                end if;
        end case;
    end process;


    -- Output assignment process
 output_assignment_process : process(current_state)
    begin
        case current_state is
            when s0 =>
                var <= "000";
            when s1 =>
                var <= "001";
            when s2 =>
                var <= "010";
            when s3 =>
                var <= "011";
				when s4 =>
                var <= "100";
        end case;
    end process;

draw : process(clk25, RST, hPos, vPos, videoOn, var)
begin
	if(RST = '1') then
		RED <= "0000";
		GREEN <= "0000";
		BLUE <= "0000";
	elsif(clk25'event and clk25 = '1') then
		if(videoOn = '1' and sw0 = '0') then
			if(((hPos >= 254 and hPos <= 364) and (vPos >= 108 and vPos <= 130)) or 
			   ((hPos >= 232 and hPos <= 430) and (vPos >= 131 and vPos <= 150)) or 
			   ((hPos >= 408 and hPos <= 474) and (vPos >= 151 and vPos <= 172)) or 
			   ((hPos >= 431 and hPos <= 474) and (vPos >= 173 and vPos <= 194)) or
			   ((hPos >= 453 and hPos <= 474) and (vPos >= 195 and vPos <= 216)) or 
			   ((hPos >= 430 and hPos <= 452) and (vPos >= 217 and vPos <= 238)) or 
			   ((hPos >= 409 and hPos <= 452) and (vPos >= 239 and vPos <= 260)) or 
			   ((hPos >= 189 and hPos <= 276) and (vPos >= 261 and vPos <= 282)) or 
			   ((hPos >= 299 and hPos <= 364) and (vPos >= 261 and vPos <= 282)) or 
			   ((hPos >= 387 and hPos <= 430) and (vPos >= 261 and vPos <= 282)) or
			   ((hPos >= 189 and hPos <= 298) and (vPos >= 283 and vPos <= 304)) or
			   ((hPos >= 321 and hPos <= 386) and (vPos >= 283 and vPos <= 304)) or
			   ((hPos >= 232 and hPos <= 298) and (vPos >= 305 and vPos <= 326))) then
				if(sw1 = '0' and sw2 ='0' and sw3 = '0') then
					RED <= "1111";
					GREEN <= "0000"; --Vermelho
					BLUE <= "0000";
				elsif(sw1 = '1' and sw2 ='0' and sw3 = '0') then
					RED <= "0000";
					GREEN <= "1111"; --Luigi
					BLUE <= "0000";
				elsif(sw1 = '0' and sw2 ='1' and sw3 = '0') then
					RED <= "0000";
					GREEN <= "0000"; --Mario2
					BLUE <= "1111";
				elsif(sw1 = '0' and sw2 ='0' and sw3 = '1') then
					RED <= "1111";
					GREEN <= "1111"; --MarioFIRE
					BLUE <= "1111";
				end if;
				
			elsif(((hPos >= 408 and hPos <= 474) and (vPos >= 108 and vPos <= 130)) or 
			      ((hPos >= 431 and hPos <= 474) and (vPos >= 131 and vPos <= 150)) or
					((hPos >= 299 and hPos <= 342) and (vPos >= 151 and vPos <= 172)) or 
					((hPos >= 364 and hPos <= 386) and (vPos >= 151 and vPos <= 172)) or
					((hPos >= 233 and hPos <= 254) and (vPos >= 173 and vPos <= 194)) or
					((hPos >= 277 and hPos <= 342) and (vPos >= 173 and vPos <= 194)) or
					((hPos >= 364 and hPos <= 430) and (vPos >= 173 and vPos <= 194)) or
					((hPos >= 233 and hPos <= 254) and (vPos >= 195 and vPos <= 216)) or
					((hPos >= 299 and hPos <= 364) and (vPos >= 195 and vPos <= 216)) or
					((hPos >= 386 and hPos <= 452) and (vPos >= 195 and vPos <= 216)) or
					((hPos >= 255 and hPos <= 342) and (vPos >= 217 and vPos <= 238)) or
					((hPos >= 254 and hPos <= 408) and (vPos >= 239 and vPos <= 260)) or
					((hPos >= 122 and hPos <= 188) and (vPos >= 261 and vPos <= 282)) or
					((hPos >= 122 and hPos <= 188) and (vPos >= 283 and vPos <= 304)) or
					((hPos >= 144 and hPos <= 166) and (vPos >= 305 and vPos <= 326))) then
				RED <= "1110";
				GREEN <= "1100"; --Cor de Pele
				BLUE <= "1011";
				
			elsif(((hPos >= 340 and hPos <= 363) and (vPos >= 151 and vPos <= 196)) or 
			      ((hPos >= 362 and hPos <= 385) and (vPos >= 195 and vPos <= 218)) or
					((hPos >= 340 and hPos <= 429) and (vPos >= 217 and vPos <= 240))) then
				RED <= "0000";
				GREEN <= "0000"; --Bigode
				BLUE <= "0000";
				
			elsif(((hPos >= 232 and hPos <= 298) and (vPos >= 151 and vPos <= 172)) or
			      ((hPos >= 210 and hPos <= 232) and (vPos >= 173 and vPos <= 194)) or
					((hPos >= 255 and hPos <= 276) and (vPos >= 173 and vPos <= 194)) or
					((hPos >= 210 and hPos <= 232) and (vPos >= 195 and vPos <= 216)) or
					((hPos >= 255 and hPos <= 298) and (vPos >= 195 and vPos <= 216)) or
					((hPos >= 210 and hPos <= 254) and (vPos >= 217 and vPos <= 238)) or
					((hPos >= 474 and hPos <= 496) and (vPos >= 261 and vPos <= 282)) or
					((hPos >= 453 and hPos <= 496) and (vPos >= 283 and vPos <= 304)) or
					((hPos >= 453 and hPos <= 496) and (vPos >= 305 and vPos <= 326)) or
					((hPos >= 453 and hPos <= 496) and (vPos >= 327 and vPos <= 348)) or
					((hPos >= 210 and hPos <= 254) and (vPos >= 349 and vPos <= 360)) or
					((hPos >= 453 and hPos <= 496) and (vPos >= 349 and vPos <= 360)) or
					((hPos >= 188 and hPos <= 254) and (vPos >= 361 and vPos <= 382)) or
					((hPos >= 188 and hPos <= 210) and (vPos >= 383 and vPos <= 404))) then
				RED <= "1011";
				GREEN <= "0101"; --Marrom
				BLUE <= "0010";
			
			elsif(((hPos >= 277 and hPos <= 298) and (vPos >= 261 and vPos <= 282)) or 
			      ((hPos >= 365 and hPos <= 386) and (vPos >= 261 and vPos <= 282)) or
				   ((hPos >= 299 and hPos <= 320) and (vPos >= 283 and vPos <= 304)) or
					((hPos >= 387 and hPos <= 408) and (vPos >= 283 and vPos <= 304)) or
					((hPos >= 299 and hPos <= 386) and (vPos >= 305 and vPos <= 326)) or
					((hPos >= 409 and hPos <= 452) and (vPos >= 305 and vPos <= 326)) or
					((hPos >= 254 and hPos <= 320) and (vPos >= 327 and vPos <= 348)) or
					((hPos >= 343 and hPos <= 452) and (vPos >= 327 and vPos <= 348)) or
					((hPos >= 255 and hPos <= 452) and (vPos >= 349 and vPos <= 360)) or
					((hPos >= 255 and hPos <= 386) and (vPos >= 361 and vPos <= 382))) then
				if(sw2 = '1' or sw3 = '1') then
					RED <= "1111";
					GREEN <= "0000"; --Calça vermelha
					BLUE <= "0000";
				else
					RED <= "0000";
					GREEN <= "0000"; --Calça azul
					BLUE <= "1111";
				end if;
			elsif(((hPos >= 387 and hPos <= 408) and (vPos >= 305 and vPos <= 326)) or
			      ((hPos >= 321 and hPos <= 342) and (vPos >= 327 and vPos <= 348))) then
						RED <= "1111";
						GREEN <= "1111"; --Amarelo
						BLUE <= "0000";
			else
				if(sw4 = '0' and sw5 = '0' and sw6 = '0' and sw7 = '0' and sw8 = '0') then
					RED <= "1111";
					GREEN <= "1111";
					BLUE <= "0000";
				elsif(sw4 = '1' and sw5 = '0' and sw6 = '0' and sw7 = '0' and sw8 = '0') then
					RED <= "0000";
					GREEN <= "0000";
					BLUE <= "1111";
				elsif(sw4 = '0' and sw5 = '1' and sw6 = '0' and sw7 = '0' and sw8 = '0') then
					RED <= "0000";
					GREEN <= "1111";
					BLUE <= "0000";
				elsif(sw4 = '0' and sw5 = '0' and sw6 = '1' and sw7 = '0' and sw8 = '0') then
					RED <= "0000";
					GREEN <= "1111";
					BLUE <= "1111";
				elsif(sw4 = '0' and sw5 = '0' and sw6 = '0' and sw7 = '1' and sw8 = '0') then
					RED <= "1111";
					GREEN <= "0000";
					BLUE <= "1111";
				elsif(sw4 = '0' and sw5 = '0' and sw6 = '0' and sw7 = '0' and sw8 = '1') then
							case var is
								when "000" => RED <= "1111";
												  GREEN <= "1111";
												  BLUE <= "0000";
								when "001" => RED <= "0000";
												  GREEN <= "0000";
										        BLUE <= "1111";
								when "010" => RED <= "0000";
										        GREEN <= "1111";
										        BLUE <= "0000";
								when "011" => RED <= "0000";
										        GREEN <= "1111";
										        BLUE <= "1111";
								when "100" => RED <= "1111";
										        GREEN <= "0000";
										        BLUE <= "1111";
							   when others => RED <= "1111";
										         GREEN <= "0000";
										         BLUE <= "0000";
							end case;
				end if;
			end if;
		elsif(videoOn = '1' and sw0 = '1') then
			if(((hPos >= 254 and hPos <= 386) and (vPos >= 64 and vPos <= 86)) or 
				((hPos >= 210 and hPos <= 254) and (vPos >= 86 and vPos <= 108)) or
				((hPos >= 386 and hPos <= 430) and (vPos >= 86 and vPos <= 108)) or
				((hPos >= 188 and hPos <= 210) and (vPos >= 108 and vPos <= 130)) or
			   ((hPos >= 430 and hPos <= 452) and (vPos >= 108 and vPos <= 130)) or	
				((hPos >= 166 and hPos <= 188) and (vPos >= 130 and vPos <= 152)) or
				((hPos >= 452 and hPos <= 474) and (vPos >= 130 and vPos <= 152)) or
				((hPos >= 166 and hPos <= 188) and (vPos >= 152 and vPos <= 174)) or
				((hPos >= 452 and hPos <= 474) and (vPos >= 152 and vPos <= 174)) or
				((hPos >= 144 and hPos <= 166) and (vPos >= 174 and vPos <= 196)) or
				((hPos >= 474 and hPos <= 496) and (vPos >= 174 and vPos <= 196)) or
				((hPos >= 144 and hPos <= 166) and (vPos >= 196 and vPos <= 218)) or
				((hPos >= 474 and hPos <= 496) and (vPos >= 196 and vPos <= 218)) or
				((hPos >= 144 and hPos <= 166) and (vPos >= 218 and vPos <= 240)) or
				((hPos >= 474 and hPos <= 496) and (vPos >= 218 and vPos <= 240)) or
				((hPos >= 144 and hPos <= 166) and (vPos >= 240 and vPos <= 262)) or
				((hPos >= 474 and hPos <= 496) and (vPos >= 240 and vPos <= 262)) or
				((hPos >= 144 and hPos <= 166) and (vPos >= 262 and vPos <= 284)) or
				((hPos >= 474 and hPos <= 496) and (vPos >= 262 and vPos <= 284)) or
				((hPos >= 144 and hPos <= 166) and (vPos >= 284 and vPos <= 306)) or
				((hPos >= 232 and hPos <= 408) and (vPos >= 284 and vPos <= 306)) or
				((hPos >= 474 and hPos <= 496) and (vPos >= 284 and vPos <= 306)) or
				((hPos >= 166 and hPos <= 232) and (vPos >= 306 and vPos <= 328)) or
				((hPos >= 276 and hPos <= 298) and (vPos >= 306 and vPos <= 328)) or
				((hPos >= 342 and hPos <= 364) and (vPos >= 306 and vPos <= 328)) or
				((hPos >= 408 and hPos <= 474) and (vPos >= 306 and vPos <= 328)) or
				((hPos >= 188 and hPos <= 210) and (vPos >= 328 and vPos <= 350)) or
				((hPos >= 276 and hPos <= 298) and (vPos >= 328 and vPos <= 350)) or
				((hPos >= 342 and hPos <= 364) and (vPos >= 328 and vPos <= 350)) or
				((hPos >= 430 and hPos <= 452) and (vPos >= 328 and vPos <= 350)) or
				((hPos >= 188 and hPos <= 210) and (vPos >= 350 and vPos <= 372)) or
				((hPos >= 430 and hPos <= 452) and (vPos >= 350 and vPos <= 372)) or
				((hPos >= 210 and hPos <= 232) and (vPos >= 372 and vPos <= 394)) or
				((hPos >= 408 and hPos <= 430) and (vPos >= 372 and vPos <= 394)) or
				((hPos >= 232 and hPos <= 408) and (vPos >= 394 and vPos <= 416))) then
				RED <= "0000";
				GREEN <= "0000"; --Preto
				BLUE <= "0000";
								
			elsif(((hPos >= 254 and hPos <= 342) and (vPos >= 86 and vPos <= 108)) or
			     ((hPos >= 254 and hPos <= 342) and (vPos >= 108 and vPos <= 130)) or
				  ((hPos >= 232 and hPos <= 364) and (vPos >= 130 and vPos <= 152)) or
				  ((hPos >= 210 and hPos <= 254) and (vPos >= 152 and vPos <= 174)) or
				  ((hPos >= 320 and hPos <= 386) and (vPos >= 152 and vPos <= 174)) or
				  ((hPos >= 166 and hPos <= 232) and (vPos >= 174 and vPos <= 196)) or
				  ((hPos >= 342 and hPos <= 474) and (vPos >= 174 and vPos <= 196)) or
				  ((hPos >= 166 and hPos <= 232) and (vPos >= 196 and vPos <= 218)) or
				  ((hPos >= 342 and hPos <= 408) and (vPos >= 196 and vPos <= 218)) or
				  ((hPos >= 452 and hPos <= 474) and (vPos >= 196 and vPos <= 218)) or
				  ((hPos >= 188 and hPos <= 232) and (vPos >= 218 and vPos <= 240)) or
				  ((hPos >= 342 and hPos <= 386) and (vPos >= 218 and vPos <= 240)) or
				  ((hPos >= 210 and hPos <= 254) and (vPos >= 240 and vPos <= 262)) or
				  ((hPos >= 320 and hPos <= 386) and (vPos >= 240 and vPos <= 262)) or
				  ((hPos >= 210 and hPos <= 408) and (vPos >= 262 and vPos <= 284)) or
				  ((hPos >= 452 and hPos <= 474) and (vPos >= 262 and vPos <= 284)) or
				  ((hPos >= 188 and hPos <= 232) and (vPos >= 284 and vPos <= 306)) or
				  ((hPos >= 408 and hPos <= 474) and (vPos >= 284 and vPos <= 306)))  then
						if(sw1 = '0' and sw2 ='0' and sw3 = '0' and sw8 = '0') then
							RED <= "1111";
							GREEN <= "0000"; --vermelho
							BLUE <= "0000";
						elsif(sw1 = '1' and sw2 ='0' and sw3 = '0' and sw8 = '0') then
							RED <= "0000";
							GREEN <= "1111"; --verde
							BLUE <= "0000";
						elsif(sw1 = '0' and sw2 ='1' and sw3 = '0' and sw8 = '0') then
							RED <= "0000";
							GREEN <= "0000"; --azul
							BLUE <= "1111";
						elsif(sw1 = '0' and sw2 ='0' and sw3 = '1' and sw8 = '0') then
							RED <= "1111";
							GREEN <= "1111"; --amarelo
							BLUE <= "0000";
						elsif(sw1 = '0' and sw2 ='0' and sw3 = '0' and sw8 = '1') then
							case var is
								when "000" => RED <= "1111";
												  GREEN <= "1111";
												  BLUE <= "0000";
								when "001" => RED <= "0000";
												  GREEN <= "0000";
										        BLUE <= "1111";
								when "010" => RED <= "0000";
										        GREEN <= "1111";
										        BLUE <= "0000";
								when "011" => RED <= "0000";
										        GREEN <= "1111";
										        BLUE <= "1111";
								when "100" => RED <= "1111";
										        GREEN <= "0000";
										        BLUE <= "1111";
							   when others => RED <= "1111";
										         GREEN <= "0000";
										         BLUE <= "0000";
							end case;
						end if;
			elsif(((hPos >= 342 and hPos <= 386) and (vPos >= 86 and vPos <= 108)) or
			     ((hPos >= 210 and hPos <= 254) and (vPos >= 108 and vPos <= 130)) or
				  ((hPos >= 342 and hPos <= 430) and (vPos >= 108 and vPos <= 130)) or
				  ((hPos >= 188 and hPos <= 232) and (vPos >= 130 and vPos <= 152)) or
				  ((hPos >= 364 and hPos <= 452) and (vPos >= 130 and vPos <= 152)) or
				  ((hPos >= 188 and hPos <= 210) and (vPos >= 152 and vPos <= 174)) or
				  ((hPos >= 254 and hPos <= 320) and (vPos >= 152 and vPos <= 174)) or
				  ((hPos >= 386 and hPos <= 452) and (vPos >= 152 and vPos <= 174)) or
				  ((hPos >= 232 and hPos <= 342) and (vPos >= 174 and vPos <= 196)) or
				  ((hPos >= 232 and hPos <= 342) and (vPos >= 196 and vPos <= 218)) or
				  ((hPos >= 408 and hPos <= 452) and (vPos >= 196 and vPos <= 218)) or
				  ((hPos >= 166 and hPos <= 188) and (vPos >= 218 and vPos <= 240)) or
				  ((hPos >= 232 and hPos <= 342) and (vPos >= 218 and vPos <= 240)) or
				  ((hPos >= 386 and hPos <= 474) and (vPos >= 218 and vPos <= 240)) or
				  ((hPos >= 166 and hPos <= 210) and (vPos >= 240 and vPos <= 262)) or
				  ((hPos >= 254 and hPos <= 320) and (vPos >= 240 and vPos <= 262)) or
				  ((hPos >= 386 and hPos <= 474) and (vPos >= 240 and vPos <= 262)) or
				  ((hPos >= 166 and hPos <= 210) and (vPos >= 262 and vPos <= 284)) or
				  ((hPos >= 408 and hPos <= 452) and (vPos >= 262 and vPos <= 284)) or
				  ((hPos >= 166 and hPos <= 188) and (vPos >= 284 and vPos <= 306)) or
				  ((hPos >= 232 and hPos <= 276) and (vPos >= 306 and vPos <= 328)) or
				  ((hPos >= 298 and hPos <= 342) and (vPos >= 306 and vPos <= 328)) or
				  ((hPos >= 364 and hPos <= 408) and (vPos >= 306 and vPos <= 328)) or
				  ((hPos >= 210 and hPos <= 276) and (vPos >= 328 and vPos <= 350)) or
				  ((hPos >= 298 and hPos <= 342) and (vPos >= 328 and vPos <= 350)) or
				  ((hPos >= 364 and hPos <= 430) and (vPos >= 328 and vPos <= 350)) or
				  ((hPos >= 210 and hPos <= 430) and (vPos >= 350 and vPos <= 372)) or
				  ((hPos >= 232 and hPos <= 408) and (vPos >= 372 and vPos <= 394))) then
						RED <= "1111";
						GREEN <= "1111"; --Branco
						BLUE <= "1111";
			else
						if(sw4 = '0' and sw5 = '0' and sw6 = '0' and sw7 = '0' and sw8 = '0') then
							RED <= "1111";
							GREEN <= "1111";
							BLUE <= "0000";
						elsif(sw4 = '1' and sw5 = '0' and sw6 = '0' and sw7 = '0' and sw8 = '0') then
							RED <= "0000";
							GREEN <= "0000";
							BLUE <= "1111";
						elsif(sw4 = '0' and sw5 = '1' and sw6 = '0' and sw7 = '0' and sw8 = '0') then
							RED <= "0000";
							GREEN <= "1111";
							BLUE <= "0000";
						elsif(sw4 = '0' and sw5 = '0' and sw6 = '1' and sw7 = '0' and sw8 = '0') then
							RED <= "0000";
							GREEN <= "1111";
							BLUE <= "1111";
					   elsif(sw4 = '0' and sw5 = '0' and sw6 = '0' and sw7 = '1' and sw8 = '0') then
							RED <= "1111";
							GREEN <= "0000";
							BLUE <= "1111";
						elsif(sw4 = '0' and sw5 = '0' and sw6 = '0' and sw7 = '0' and sw8 = '1') then
							case var is
								when "000" => RED <= "1111";    
												  GREEN <= "0000";  
												  BLUE <= "1111";   
												  
								when "001" => RED <= "1111";    
												  GREEN <= "1111";  
										        BLUE <= "0000";   
												  
								when "010" => RED <= "1111";   
										        GREEN <= "0000"; 
										        BLUE <= "1111"; 
												  
								when "011" => RED <= "0000";     
										        GREEN <= "1111";   
										        BLUE <= "0000";    
												    
								when "100" => RED <= "0000";     
										        GREEN <= "1111";   
										        BLUE <= "1111";    
												  
							   when others => RED <= "1111";    
										         GREEN <= "0000";  
										         BLUE <= "0000";   
							end case;
						end if;
			end if;
		elsif(videoOn = '0') then
			RED <= "0000";
			GREEN <= "0000";
			BLUE <= "0000";
		end if;
	end if;
end process;
	
end final; 

