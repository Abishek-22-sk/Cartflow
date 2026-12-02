import { Component } from '@angular/core';
import { LoginUser } from '../../model/loginuser';
import { CommonService } from '../../Service/CommonService';
import { Router } from '@angular/router';
import { FormsModule } from '@angular/forms';


@Component({
  selector: 'app-login',
  imports: [FormsModule],
  templateUrl: './login.html',
  styleUrl: './login.css',
})
export class Login {
 login:LoginUser = 
 { 
  email : '',
  password : ''
}
sussessmsg ='';
errormsg = '';

constructor(  private commonService: CommonService,
  private router: Router){}

onlogin(){
    this.commonService.LoginUser(this.login).subscribe({

      next: (res) => {

        console.log('Login response:', res);

        if (res) {
          this.router.navigate(['/create-user']);
        } else {
          this.errormsg = 'Invalid email or password';
        }

      },

      error: (err) => {
        console.error(err);
        this.errormsg = 'Invalid email or password';
      }

    });
  }
}
