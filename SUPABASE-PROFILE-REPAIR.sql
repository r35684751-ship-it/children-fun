ALTER TABLE public.website_submissions
ADD COLUMN IF NOT EXISTS edit_token text;

CREATE UNIQUE INDEX IF NOT EXISTS website_submissions_profile_id_unique
ON public.website_submissions(profile_id)
WHERE profile_id IS NOT NULL;

DROP POLICY IF EXISTS "Allow website submission update"
ON public.website_submissions;

DROP POLICY IF EXISTS "Allow website submission insert"
ON public.website_submissions;

CREATE POLICY "Allow public website submission insert"
ON public.website_submissions
FOR INSERT TO anon, authenticated
WITH CHECK (true);

REVOKE UPDATE ON public.website_submissions FROM anon, authenticated;

CREATE OR REPLACE FUNCTION public.save_kids_profile(
    p_profile_id text,
    p_edit_token text,
    p_profile jsonb,
    p_source_url text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    existing_token text;
BEGIN
    IF p_profile_id IS NULL OR length(p_profile_id) < 1
       OR p_edit_token IS NULL OR length(p_edit_token) < 32
       OR p_profile IS NULL THEN
        RAISE EXCEPTION 'Invalid profile information';
    END IF;

    SELECT edit_token INTO existing_token
    FROM public.website_submissions
    WHERE profile_id = p_profile_id
    FOR UPDATE;

    IF NOT FOUND THEN
        INSERT INTO public.website_submissions
        (profile_id,page_name,form_name,user_name,user_email,form_data,source_url,edit_token)
        VALUES
        (p_profile_id,'Kids Profile','Kids Profile',
         COALESCE(p_profile->>'name','Unknown'),
         p_profile->>'email',
         p_profile || jsonb_build_object('record_type','kids_profile'),
         p_source_url,p_edit_token);
    ELSIF existing_token IS NULL OR existing_token <> p_edit_token THEN
        RAISE EXCEPTION 'Profile ownership verification failed';
    ELSE
        UPDATE public.website_submissions
        SET user_name=COALESCE(p_profile->>'name','Unknown'),
            user_email=p_profile->>'email',
            form_data=p_profile || jsonb_build_object('record_type','kids_profile'),
            source_url=p_source_url
        WHERE profile_id=p_profile_id
          AND edit_token=p_edit_token;
    END IF;

    RETURN jsonb_build_object('success',true);
END;
$$;

REVOKE ALL ON FUNCTION public.save_kids_profile(text,text,jsonb,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.save_kids_profile(text,text,jsonb,text) TO anon, authenticated;
