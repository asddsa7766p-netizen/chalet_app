-- Shalyehati RLS Policies - Fixed recursion

-- Users RLS (no recursion)
CREATE POLICY "Enable insert for authenticated users" ON public.users FOR INSERT WITH CHECK (true);
CREATE POLICY "Users can view own profile" ON public.users FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON public.users FOR UPDATE USING (auth.uid() = id);

-- Service Role bypass (for admin)
CREATE POLICY "Service role full access" ON public.users FOR ALL USING (false) WITH CHECK (false);


-- Users: users can see own profile

CREATE POLICY "Users can view own profile" ON public.users
FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile during signup" ON public.users
FOR INSERT WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON public.users
FOR UPDATE USING (auth.uid() = id);


-- Chalets: guests see approved available, owners own, admins all
CREATE POLICY "Guests view approved chalets" ON public.chalets
FOR SELECT USING (is_approved AND is_available);

CREATE POLICY "Owners manage own chalets" ON public.chalets
FOR ALL USING (owner_id = auth.uid() OR (SELECT role FROM public.users WHERE id = auth.uid()) = 'admin');

-- Bookings: guests own bookings, owners their chalet bookings, admins all
CREATE POLICY "Guests own bookings" ON public.bookings
FOR ALL USING (guest_id = auth.uid());

CREATE POLICY "Owners bookings for their chalets" ON public.bookings
FOR SELECT USING (chalet_id IN (SELECT id FROM chalets WHERE owner_id = auth.uid()));

CREATE POLICY "Admins all bookings" ON public.bookings
FOR ALL USING ((SELECT role FROM public.users WHERE id = auth.uid()) = 'admin');

-- Reviews: guests own, owners/admins chalet reviews
CREATE POLICY "Users own reviews" ON public.reviews
FOR ALL USING (guest_id = auth.uid());

CREATE POLICY "Chalet owners reviews" ON public.reviews
FOR SELECT USING (chalet_id IN (SELECT id FROM chalets WHERE owner_id = auth.uid()));

-- Notifications: own only
CREATE POLICY "Own notifications" ON public.notifications
FOR ALL USING (user_id = auth.uid());

-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE chalets ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

