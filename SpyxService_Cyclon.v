//MODULE

module SpyxService_Cyclon (
		// Ports
		// Direction	Type			Size		Name
			input 									clk,
			input										rst,
			//PLAYER_1
			input										btn_left_p1, 
			input										btn_right_p1,
			input										btn_up_p1,
			input										btn_down_p1,
			//PLAYER_2
			input										btn_left_p2,
			input										btn_right_p2,
			input										btn_up_p2,
			input										btn_down_p2,
			//MATRiX
			output		reg			[9:0]		x,
			output		reg			[9:0]		y 
			
			);
	
		// Wrowres and Regrowsters 
		
		
			// Variables para el control de tiempo 
							reg			[15:0]	counter_ms; 
							parameter				mseconds = 65536;
							reg						enable_ms; 
							
							reg 			[7:0]		counter_movement; 
							parameter				time_movement = 128;	
							reg						enable_movement; 	
						
							reg			[7:0]		blink_timer;			// Temporizador para el parpadeo
							parameter				blink_time = 256; 
							
							reg			[7:0]		blink_timer_2;			// Temporizador para el parpadeo
							parameter				blink_time_2 = 200; 
							
				
							reg						blink_toggle;			// Controla si la pantalla estÃ¡ encendida o apagada
							reg 			[1:0] 	blink_counter;			// NÃºmero de parpadeos completados
							
							reg		 	[7:0] 	animation_timer;
							parameter 				animation_speed = 128;
							
							reg			[7:0]		bullet_timer; // Temporizador para nueva bala
							parameter				bullet_time = 25; 
							
							reg 			[7:0]		laser_timer;    // Temporizador para el lÃ¡ser
							parameter 				laser_time = 25; // Intervalo de generaciÃ³n del lÃ¡ser
							reg						blink_toggle_laser;			// Controla si la pantalla estÃ¡ encendida o apagada
							reg 			[7:0] 	laser_solid_timer; // Temporizador para el estado sÃ³lido del lÃ¡ser
							parameter 				laser_solid_time = 2; // Tiempo que permanece el lÃ¡ser sÃ³lido

							
							
							
			// PARAMETROS DEL MUNDO 
				//Variables de los juhadores 
			
							reg			[3:0]		x1,y1; 					//Player 1 coordinates
							reg			[3:0]		x2,y2;					//Player 2 coordinates
							reg			[3:0]		x_ball, y_ball; 		//Ball's coordinates 
							
							
							parameter				WIDTH 	= 3; 			//Player 1 and Player 2 Widht		
							parameter				HEIGHT	= 1; 			//Player 1 and Player 2 Height 
			
				//Variables de marcadores 
							
							reg 			[1:0]		score_p1, score_p2;		//Score Player 
							reg			[3:0]		x_score_p1, y_score_p1;
							reg			[3:0]		x_score_p2, y_score_p2;
				//Variables de la pelota
							
							parameter				WIDTH_BALL = 1; 		//Parametros de la pelota 
							reg 						reset_ball;
							integer					dx,dy; 					//Ball's direction
							
							integer next_x_ball; 
							integer next_y_ball; 
							
				//Variables de la bala
					
							reg 			[3:0] 	bullet_x; 			 // Columna actual de la bala
							reg 			[3:0] 	bullet_y; 			 // Fila actual de la bala
							reg 						bullet_active;	    // Indica si la bala estÃ¡ activa
							reg 						bullet_dir;    	 // DirecciÃ³n de la bala (1: derecha, 0: izquierda)
							reg 						new_bullet;   // Indica cuÃ¡ndo generar una nueva bala

							
							parameter 				BULLET_WIDTH = 2; 
				
				//Variables del laser 
							reg 			[3:0] 	laser_col;      // Columna del lÃ¡ser
							reg 						laser_active;         // Indica si el lÃ¡ser estÃ¡ activo
							reg 			[3:0] 	laser_blink;    // Controla el estado de parpadeo
							

				
							
				// GeneraciÃ³n dinÃ¡mica de las filas
							integer col; // Ãndice de columnas
							integer row; // Ãndice de filas (usado para comparar con y)
							
							
				// MÃ¡quinas de Estado 
					//Estado de Juego
							parameter GAME_PLAY = 0, GAME_PAUSE = 1,GAME_WINNER = 2;
							reg [1:0] game_state;
					//Jugador que realiza el saque 
							parameter Player_1 = 0, Player_2 = 1; 
							reg current_server;
					// Jugador Ganador 
							parameter Winner_1 = 0, Winner_2 = 1; 
							reg winner; 
							reg [3:0] animation_row;
							
				//Generador de nÃºmeros aleatorios 
							reg [3:0] lfsr;   // Registro de desplazamiento de 4 bits
					
							
							
// ASSIGMENTS


	//Sequential 

	always @(posedge clk or posedge rst) begin
        if ( rst ) begin
            // InicializaciÃ³n de coordenadas de los personajes
            x1 <= 4;      y1 <= 8; 
            x2 <= 3; 	  y2 <= 1;
				x_ball <= 5;  y_ball <= 5; 
				dx <= 0; 	  dy <= 0;  
				
				x_score_p1 <= 7; y_score_p1 <= 9;
				x_score_p2 <= 0; y_score_p2 <= 0;
			
				reset_ball <= 0;
				
				// InicializaciÃ³n de puntuaciÃ³n de los personajes 
				score_p1 <= 0;
				score_p2 <= 0;
				
				// InicializaciÃ³n de bala 
				
				bullet_x <= 0;
				bullet_y <= 0;
				bullet_active <= 0;
				bullet_timer <= 0;
				

            // InicializaciÃ³n de temporizadores
            counter_ms <= 0;
            enable_ms <= 0;
				
				counter_movement <= 0; 
				enable_movement 	<= 0; 
				 

            // InicializaciÃ³n de salidas
            x <= 10'b0;
            y <= 10'b1111111110; // Activa la primera fila
				
				//InicializaciÃ³n de estado de juego 
				game_state = GAME_PLAY; 
				
				//InicializaciÃ³n del saque 
				current_server = Player_1; 
				
				//Estado de las lÃ­neas de gane 
				animation_row <= -1; 		//Valor por Default 
				
				//GeneraciÃ³n de pseudo aleatoriedad
				
				lfsr <= 4'b1001;  // Estado inicial del LFSR
				
				// InicializaciÃ³n del lÃ¡ser
				laser_col <= 0;       // Columna inicial del lÃ¡ser
				laser_active <= 0;    // El lÃ¡ser empieza desactivado
				laser_blink <= 0;     // Sin parpadeo inicial
				laser_timer <= 0;     // Temporizador reseteado
				blink_toggle_laser <= 0; 
				laser_solid_timer <= 0;
								
				
        end else begin
			
/****************	BLOQUE DE CONTROL DE TIEMPO *******************/ 

			enable_ms  			<= 0; 
			enable_movement 	<= 0;
			
			counter_ms <= counter_ms + 1'd1;
			
			if ( counter_ms == ( mseconds - 1 ) )
			begin
				enable_ms <= 1; 
				//Movement time control 
				counter_movement  <= counter_movement + 1'd1; 
				if ( counter_movement == ( time_movement - 1 ) )
					enable_movement <= 1; 
			end
			
/****************************************************************/

/****************	GENERACIÃN DE NÃMEROS ALEATORIOS *******************/ 
	

			lfsr <= {lfsr[2] ^ lfsr[0], lfsr[3:1]};

/*********************************************************************/

			
			
				// Control de movimiento
				
		
			if ( enable_movement) begin
			
				// Control de GeneraciÃ³n de Balas 
			
				if (bullet_timer == (bullet_time - 1 ) ) begin // Ajusta el tiempo segÃºn tu requerimiento
					bullet_timer <= 0;
					new_bullet <= 1;
				end else begin
					bullet_timer <= bullet_timer + 1;
					new_bullet <= 0;
				end
			
				
				// Control de GeneraciÃ³n de Laser 
				
				if (laser_timer == (laser_time - 1)) begin
					 laser_timer <= 0;
					 
					 if (!laser_active) begin
						  laser_active <= 1;          // Activar el lÃ¡ser
						  laser_col <= lfsr[2:0]+1;     // Elegir columna pseudoaleatoria (0-9)
						  laser_blink <= 6;           // Inicializar parpadeo (2 ciclos)
						  blink_toggle_laser <= 0;    // Asegurarse de que comience apagado
					 end
					 
				end else begin
					 laser_timer <= laser_timer + 1;
				end
					
				
				// Control del temporizador del estado sÃ³lido
			  if (laser_active && laser_blink == 0) begin
					if (laser_solid_timer == (laser_solid_time - 1)) begin
						 laser_solid_timer <= 0;     // Reinicia el temporizador
						 laser_active <= 0;         // Apaga el lÃ¡ser
					end else begin
						 laser_solid_timer <= laser_solid_timer + 1;
					end
			  end
				
				
			// Proyecta la nueva posiciÃ³n de la pelota
				next_x_ball = x_ball + dx;
				next_y_ball = y_ball + dy;
				
				//DINAMICA DE PELOTA 
				//DetecciÃ³n de colisiones	
					
				if( y_ball == 1 && dy == -1 || 
				   (bullet_x >= x2 && bullet_x < x2 + WIDTH) && bullet_y == y2 ||
					(laser_col >= x2 && laser_col < (x2 + WIDTH) && y2 >= 1 && y2 <= 8 && laser_active && laser_blink == 0 )) begin  //Colision Superior 
			
					if(score_p1 == 3 ) begin
							score_p1 <= 0; 
							score_p2 <= 0; 
							
							winner = Winner_1; 
							game_state = GAME_WINNER;
							animation_row <= 1;
							
					end else begin
					
						score_p1 <= score_p1 + 1'd1;
						game_state = GAME_PAUSE;
						reset_ball <= 1'd1; 	
						
						blink_counter <= 0;       // Resetea el contador de parpadeos
						blink_toggle <= 0;        // Comienza con la pantalla apagada
						blink_timer <= 0;         // Resetea el temporizador de parpadeo
						
						current_server = Player_2; //Saca jugador 2
						
					end
					
					
				end 
				
				if ( y_ball == 8 && dy == 1 || 
				   (bullet_x >= x1 && bullet_x < x1 + WIDTH) && bullet_y == y1 ||
					(laser_col >= x1 && laser_col < (x1 + WIDTH) && y1 >= 1 && y1 <= 8 && laser_active && laser_blink == 0 ) ) begin //Colision Inferior
				
				
					if(score_p2 == 3 ) begin
					
							score_p1 <= 0; 
							score_p2 <= 0;
						
							winner = Winner_2;
							game_state = GAME_WINNER;
							animation_row <= 8;	
							
					end else begin
				
						score_p2 <= score_p2 + 1'd1; 
						game_state = GAME_PAUSE;
						reset_ball <= 1'd1; 
						
						blink_counter <= 0;       // Resetea el contador de parpadeos
						blink_toggle <= 0;        // Comienza con la pantalla apagada
						blink_timer <= 0;         // Resetea el temporizador de parpadeo
						
						current_server = Player_1; //Saca Jugador 1 
						
					end	
					
				end
			
					
					
	
				if (!reset_ball && game_state == GAME_PLAY ) begin
					
					if( x_ball == 1 && dx == -1)	//Colision Pared Derecha
						dx <= 1'd1; 
					else if ( x_ball == 8 && dx == 1) //Colision Pared Izquierda
						dx <= -1'd1; 
						
					
					if (next_y_ball == ( y1 ) && next_x_ball == x1 ) begin 
						dy <= -1; // Rebota hacia arriba
						dx <= -1; 
						y_ball <= y1 - 1;
					end else if ( next_y_ball == ( y1 ) && next_x_ball == ( x1 + ( WIDTH - 2) ) ) begin
						dy <= -1; // Rebota hacia arriba
						dx <= 0; 
						y_ball <= y1 - 1;
					end else if ( next_y_ball == ( y1 ) && next_x_ball ==( x1 + ( WIDTH - 1)) ) begin 
						dy <= -1; // Rebota hacia arriba
						dx <= 1;
						y_ball <= y1 - 1;
					end
						
					if ( next_y_ball == ( y2 ) && next_x_ball == x2 ) begin
						dy <=  1; // Rebota hacia abajo
						dx <= -1;
						y_ball <= y2 + 1;
					end else if (next_y_ball == ( y2 ) && next_x_ball == ( x2 + ( WIDTH - 2) ) ) begin 
						dy <= 1; // Rebota hacia arriba
						dx <= 0;
						y_ball <= y2 + 1;
					end else if ( next_y_ball == ( y2 ) && next_x_ball ==( x2 + ( WIDTH - 1)) ) begin 
						dy <= 1; // Rebota hacia arriba
						dx <= 1;
						y_ball <= y2 + 1;
					end
					
					
					// Actualiza la posiciÃ³n de la pelota solo si no hubo colisiÃ³n
					if ((next_y_ball!= y1 || next_x_ball < x1 || next_x_ball >= x1 + WIDTH) &&
						(next_y_ball != y2 || next_x_ball < x2 || next_x_ball >= x2 + WIDTH)) begin
							x_ball <= x_ball + dx;
							y_ball <= y_ball + dy;
					end
					
				end else begin 
						// Reinicio de la pelota
		
				  x1 <= 4;      y1 <= 8; 
				  x2 <= 3; 	    y2 <= 1;
				  dx <= 0; 		 dy <= 0; 
				  
				  bullet_x <= 0;
				  bullet_y <= 0;
				  bullet_active <= 0;
				  
				  laser_col <= 0;       // Columna inicial del lÃ¡ser
				  laser_active <= 0;    // El lÃ¡ser empieza desactivado
				  laser_blink <= 0;     // Sin parpadeo inicial
				  laser_timer <= 0;     // Temporizador reseteado
				  blink_toggle_laser <= 0; 
				  laser_solid_timer <= 0;
				  
				  if (current_server == Player_1 ) begin
				      x_ball <= 5;  y_ball <= 5; 
				  end else begin
						x_ball <= 4;  y_ball <= 4; 
				  end 
				  
			end 
				
			


/****************	BLOQUE DE CONTROL DE JUGADORES ****************/ 
			
			if ( game_state == GAME_PLAY ) begin
			//MOVIMIENTOS DE JUGADORES
				if (btn_left_p1 && x1 < 7)
					x1 <= x1 + 1'd1; // Mover a la izquierda
			   if (btn_right_p1 && x1 > 0)
					x1 <= x1 - 1'd1; // Mover a la derecha
					
				if (btn_up_p1 && y1 > 5 )
					y1 <= y1 - 1'd1;  // Mover arriba
				if (btn_down_p1 && y1 < 8 )
					y1 <= y1 + 1'd1; 	// Mover abajo
					
				if (btn_left_p2 && x2 >0 )
					x2 <= x2 - 1'd1; // Mover a la izquierda
			   if (btn_right_p2 && x2 < 7)
					x2 <= x2 + 1'd1; // Mover a la derecha
					
				if (btn_up_p2 && y2 < 4 )
					y2 <= y2 + 1'd1;  // Mover arriba
				if (btn_down_p2 && y2 > 1 )
					y2 <= y2 - 1'd1; 	// Mover abajo
			end
			
/****************************************************************/

/***************  BLOQUE DE CONTROL BALA ****************/ 

			if (new_bullet) begin
			
				  bullet_active <= 1;
				  bullet_y <= lfsr[2:0]; // Fila inicial (1 a 8)
				  bullet_dir <= lfsr[3];     // DirecciÃ³n
				  bullet_x <= (lfsr[3] == 1) ? 0 : 9; // Empieza en el borde izquierdo o derecho
				  
			 end else if (bullet_active) begin
				  // Movimiento de la bala
				  
				  if (bullet_dir == 1) begin
				  
						if (bullet_x < 9) bullet_x <= bullet_x + 1;
						else bullet_active <= 0; // Desactiva si sale del Ã¡rea
						
				  end else begin
				  
						if (bullet_x > 0) bullet_x <= bullet_x - 1;
						else bullet_active <= 0; // Desactiva si sale del Ã¡rea
						
				  end
			 end
			 
/**********************************************************/			
		end 
							
					

            if (enable_ms) begin
						
                // Actualiza la fila activa (y)
                y <= { y[8:0], y[9] }; // Desplazamiento cÃ­clico de filas

                // Determina quÃ© fila estÃ¡ activa
                case (y)
						  10'b0111111111: row = 0;
                    10'b1111111110: row = 1;
                    10'b1111111101: row = 2;
                    10'b1111111011: row = 3;
                    10'b1111110111: row = 4;
                    10'b1111101111: row = 5;
                    10'b1111011111: row = 6;
                    10'b1110111111: row = 7;
                    10'b1101111111: row = 8;
                    10'b1011111111: row = 9;
                    default: row = -1; // Valor inesperado
                endcase
					 
					 // Control del parpadeo del lÃ¡ser
				
				if (laser_active && laser_blink > 0) begin
				
					 if (blink_timer_2 == (blink_time_2 - 1)) begin
						  blink_timer_2 <= 0;
						  blink_toggle_laser <= ~blink_toggle_laser; 
						  laser_blink <= laser_blink - 1;  // Reducir el contador de parpadeo
					 end else begin
						  blink_timer_2 <= blink_timer_2 + 1;
					 end
					 
				end else if (laser_active && laser_blink == 0) begin
						  blink_toggle_laser <= 1; // Asegura que el lÃ¡ser permanezca sÃ³lido
				end
					 
					 if ( game_state == GAME_WINNER ) begin
					 
						 if (animation_timer == animation_speed - 1) begin
								 animation_timer <= 0;
								 if (!winner && animation_row < 8) begin
									  animation_row <= animation_row + 1; // Avanza hacia Player 1
								 end else if (winner && animation_row > 1) begin
									  animation_row <= animation_row - 1; // Avanza hacia Player 2
								 end else begin
									  // AnimaciÃ³n completa
									  game_state = GAME_WINNER;
									  score_p1 <= 0;
									  score_p2 <= 0;
								 end
							end else begin
								 animation_timer <= animation_timer + 1;
							end
						end
						
					 
					 // Genera el contenido de la fila activa para x
						x <= 10'b0; // Reinicia x

						if (game_state == GAME_WINNER) begin
							 for (col = 0; col < 10; col = col + 1) begin
								  if ((col == 0 || col == 4 || col == 5 || col == 9) && row == animation_row) begin
										x[col] <= 1; // AnimaciÃ³n de victoria
								  end else begin
										x[col] <= 0; // Fondo
								  end
							 end
						end else if ( game_state == GAME_PAUSE || game_state == GAME_PLAY) begin
							 if ( !blink_toggle  ) begin
									 for (col = 0; col < 10; col = col + 1) begin
										  if ((row >= y1 && row < y1 + HEIGHT) && (col >= x1 && col < x1 + WIDTH)) begin
												x[col] <= 1; // Celda ocupada por personaje 1
										  end else if ((row >= y2 && row < y2 + HEIGHT) && (col >= x2 && col < x2 + WIDTH)) begin
												x[col] <= 1; // Celda ocupada por personaje 2
										  end else if ((row >= y_ball && row < y_ball + HEIGHT) && (col >= x_ball && col < x_ball + WIDTH_BALL)) begin
												x[col] <= 1; // Celda ocupada por pelota
										  end else if ((row >= y_score_p1 && row < y_score_p1 + HEIGHT) && (col >= x_score_p1 && col < x_score_p1 + score_p1)) begin
												x[col] <= 1; // PuntuaciÃ³n de Jugador Uno
										  end else if ((row >= y_score_p2 && row < y_score_p2 + HEIGHT) && (col >= x_score_p2 && col < x_score_p2 + score_p2)) begin
												x[col] <= 1; // PuntuaciÃ³n de Jugador Dos
										  end else if (bullet_active && row == bullet_y && col >= bullet_x && col < bullet_x + BULLET_WIDTH) begin
												x[col] <= 1; // La bala ocupa esta celda
										  end else if (laser_active) begin
												 if (laser_blink == 0) begin
													  // LÃ¡ser sÃ³lido
													  if (col == laser_col && row >= 1 && row <= 8) begin
															x[col] <= 1;
													  end
												 end else begin
													  // LÃ¡ser parpadeando
													  if (col == laser_col && row >= 1 && row <= 8 ) begin
												        if (blink_toggle_laser)
														     x[col] <= 1;
														   else
															  x[col] <= 0;
													  end 
												 end
										  end else begin
												x[col] <= 0; // Fondo
										  end
									 end
							  end else begin
								x <= 10'b0; // Apaga todo en otros casos
							  end						 
						end
					  
					 /******************	BLOQUE DE CONTROL DE PARPADEO *******************/ 

				if (game_state == GAME_PAUSE) begin
					 if (blink_timer == (blink_time - 1)) begin // Ajusta el valor segÃºn tu temporizador
						  blink_timer <= 0;
						  blink_toggle <= ~blink_toggle; // Alterna entre encendido y apagado
						  if (blink_toggle) begin
								blink_counter <= blink_counter + 1;
						  end
					 end else begin
						  blink_timer <= blink_timer + 1;
					 end


					 // Finaliza el parpadeo despuÃ©s de 3 ciclos
					 if (blink_counter == 3) begin
						  game_state <= GAME_PLAY; // Regresa al estado de juego
						  reset_ball <= 0;        // Listo para continuar el juego
						  
						  blink_counter <= 0;       // Resetea el contador de parpadeos
						  blink_toggle <= 0;        // Comienza con la pantalla apagada
						  blink_timer <= 0;         // Resetea el temporizador de parpadeo
						  
						  
					 end
				end

					/****************************************************************/		 
					 
            end
        end
    end

endmodule
