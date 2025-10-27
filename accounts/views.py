from django.shortcuts import render, redirect
from .models import Login # Import our Login model

def register_view(request):
    if request.method == 'POST':
        username = request.POST.get('username')
        password = request.POST.get('password')

        # Check if user already exists
        if Login.objects.filter(username=username).exists():
            return render(request, 'register.html', {'message': 'User already exists!'})

        # [cite_start]Create new user [cite: 19]
        Login.objects.create(username=username, password=password)
        return redirect('login') # Redirect to login after successful registration

    return render(request, 'register.html')

def login_view(request):
    if request.method == 'POST':
        username = request.POST.get('username')
        password = request.POST.get('password')

        # [cite_start]Check if user exists and password is correct [cite: 18, 31]
        try:
            user = Login.objects.get(username=username, password=password)
            # If login is successful, store username in the session
            request.session['username'] = user.username
            return redirect('home')
        except Login.DoesNotExist:
            return render(request, 'login.html', {'message': 'Invalid credentials!'})

    return render(request, 'login.html')

def home_view(request):
    # Check if user is logged in (username is in session)
    username = request.session.get('username')
    if not username:
        return redirect('login')

    # [cite_start]Pass the username to the template [cite: 20, 24]
    return render(request, 'home.html', {'username': username})

def logout_view(request):
    # [cite_start]Clear the session to log the user out [cite: 25]
    try:
        del request.session['username']
    except KeyError:
        pass # User was not logged in anyway

    return redirect('login') # Redirect to login page